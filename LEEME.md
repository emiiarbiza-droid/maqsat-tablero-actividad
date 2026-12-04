# Maqsat · Tablero de actividad

Página web estática: `index.html` + los datos cifrados en `datos/*.enc`. No necesita servidor ni base de datos.

## Acceso con contraseña

Los datos están cifrados (AES-256, clave derivada de la contraseña con PBKDF2-SHA256). La página pide la contraseña y descifra los datos en el navegador; sin ella los archivos de `datos/` no se pueden leer. El código de la página sí es visible, pero no contiene datos.

La contraseña no está en este repositorio. La contraseña queda guardada solo mientras la pestaña está abierta.

## Actualizar los datos o cambiar la contraseña

1. Tener los tres CSV nuevos (`diario.csv`, `geocercas_camion.csv`, `estado_equipos.csv`) en una carpeta **fuera** de este repositorio.
2. Cifrarlos (pide la contraseña sin mostrarla):

   ```powershell
   powershell -File herramientas\cifrar.ps1 -Origen C:\ruta\a\los\csv
   ```

3. Subir los `.enc` nuevos. Para cambiar la contraseña, cifrar con la nueva.

Nunca subir los `.csv` sin cifrar.

## Publicación

GitHub Pages: **Settings → Pages → Deploy from a branch → main / (root)**.

## Notas

- Los filtros quedan en la dirección (después de `#`), así un link puede abrir el tablero ya filtrado.
- El combustible es una **estimación** (km ÷ km por litro + horas de ralentí × litros por hora); los dos supuestos se cambian en la sección de combustible.
- Los gráficos usan la librería d3, que se carga desde cdn.jsdelivr.net.
