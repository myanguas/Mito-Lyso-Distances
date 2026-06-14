setBatchMode(true);

// =========================
// 0. PARÁMETROS AJUSTABLES
// =========================
mitoSigma = 1;
lysoSigma = 1;

minSize = 0.0;
maxSize = 999999999;
minCirc = 0.30;
maxCirc = 1.00;

// =========================
// 1. IMAGEN ORIGINAL
// =========================
origName = getTitle();
run("Clear Results");

getDimensions(w, h, c, z, t);
if (c < 2) exit("La imagen debe tener al menos 2 canales");

origDir = getInfo("image.directory");
if (origDir == "") origDir = getDirectory("image");
if (origDir == "") exit("FIJI no puede detectar la carpeta de la imagen original.");

getPixelSize(unit, pw, ph);

print("Imagen: " + origName);
print("Unidad detectada = " + unit);
print("Pixel width = " + pw);
print("Pixel height = " + ph);

// Comprobar que la imagen está calibrada
if (unit == "pixel" || pw == 1 || ph == 1) {
    exit("ALERTA: la imagen parece no estar calibrada. Las distancias estarían en píxeles, no en micras.");
}

// Comprobar que los píxeles son cuadrados
if (abs(pw - ph) > 0.000001) {
    exit("ALERTA: los píxeles no son cuadrados. pw y ph son diferentes.");
}

// =========================
// 2. MITOCONDRIA
// =========================
selectWindow(origName);
Stack.setChannel(1);
run("Duplicate...", "title=MitoRaw");

selectWindow("MitoRaw");
run("Gaussian Blur...", "sigma=" + mitoSigma);
setAutoThreshold("Otsu");

// Forzar polaridad correcta para Distance Map
setOption("BlackBackground", false);
run("Convert to Mask");
rename("MitoMask");

selectWindow("MitoMask");
run("Duplicate...", "title=MitoDistanceMap");
selectWindow("MitoDistanceMap");
run("Distance Map");

// =========================
// 3. LISOSOMAS
// =========================
selectWindow(origName);
Stack.setChannel(2);
run("Duplicate...", "title=LysoRaw");

selectWindow("LysoRaw");
run("Gaussian Blur...", "sigma=" + lysoSigma);
setAutoThreshold("Otsu");
run("Convert to Mask");
rename("LysoMask");

// =========================
// 3A. ANÁLISIS
// =========================
selectWindow("LysoMask");
run("Duplicate...", "title=LysoMask_Analysis");

selectWindow("LysoMask_Analysis");
run("Set Scale...", "distance=0 known=0 pixel=1 unit=pixel");

run("8-bit");
setThreshold(1, 255);
run("Convert to Mask");
run("Invert");
run("Watershed");

run("Set Measurements...", "centroid area redirect=None decimal=3");
run("Analyze Particles...", "size=" + minSize + "-" + maxSize + " circularity=" + minCirc + "-" + maxCirc + " display clear");

n = nResults;
if (n == 0) exit("No se detectaron lisosomas");

// =========================
// 3B. CENTROIDES
// =========================
cx_px = newArray(n);
cy_px = newArray(n);
cx_cal = newArray(n);
cy_cal = newArray(n);

for (i = 0; i < n; i++) {
    cx_px[i] = getResult("X", i);
    cy_px[i] = getResult("Y", i);

    cx_cal[i] = cx_px[i] * pw;
    cy_cal[i] = cy_px[i] * ph;
}

// =========================
// 4. DISTANCIAS
// =========================
dist_px = newArray(n);
dist_um = newArray(n);

selectWindow("MitoDistanceMap");
distW = getWidth();
distH = getHeight();

for (i = 0; i < n; i++) {
    x = round(cx_px[i]);
    y = round(cy_px[i]);

    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x >= distW) x = distW - 1;
    if (y >= distH) y = distH - 1;

    dpx = getPixel(x, y);
    dist_px[i] = dpx;
    dist_um[i] = dpx * pw;
}

// =========================
// 5. RESULTADOS
// =========================
run("Clear Results");

for (i = 0; i < n; i++) {
    setResult("Image", i, origName);
    setResult("Distance_" + unit, i, dist_um[i]);
}
updateResults();

// =========================
// 6. GUARDAR CSV (CORREGIDO)
// =========================
file = origDir + "mito_lyso_distances.csv";

newCol = origName + "\n";
for (i = 0; i < n; i++) {
    newCol = newCol + dist_um[i] + "\n";
}

if (!File.exists(file)) {
    File.saveString(newCol, file);
} else {
    old = File.openAsString(file);

    oldLines = split(old, "\n");
    newLines = split(newCol, "\n");

    maxLines = oldLines.length;
    if (newLines.length > maxLines) maxLines = newLines.length;

    merged = "";

    for (i = 0; i < maxLines; i++) {
        left = "";
        right = "";

        if (i < oldLines.length) left = oldLines[i];
        if (i < newLines.length) right = newLines[i];

        // 👇 CAMBIO CLAVE AQUÍ
        merged = merged + left + ";" + right + "\n";
    }

    File.saveString(merged, file);
}

print("CSV guardado automáticamente en: " + file);

// =========================
// 7. LIMPIEZA
// =========================
if (isOpen("MitoRaw")) close();
if (isOpen("MitoMask")) close();
if (isOpen("MitoDistanceMap")) close();
if (isOpen("LysoRaw")) close();
if (isOpen("LysoMask")) close();
if (isOpen("LysoMask_Analysis")) close();

selectWindow(origName);
setBatchMode(false);