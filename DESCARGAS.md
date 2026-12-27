# BIOS modificada, utilidades y drivers de la X99-TF

[Volver a la guía](README.md)

## Archivos de la prueba

| Recurso | Descarga de origen | Para qué sirve |
|---|---|---|
| Mod de yadrik, X9CD4 Ver 002 | [X99-CD4-GAMING_X9CD4002_for-F8.zip](https://forums.overclockers.ru/download/file.php?id=333596) · [Publicación del autor](https://forums.overclockers.ru/viewtopic.php?p=18607621#p18607621) | Port de X99-CD4 GAMING para F8 con Trusted Computing, Secure Boot y ReBar |
| Intel Flash Programming Tool, versión ejecutada 9.1.10.1000 | [Paquete en E5450](https://e5450.com/wp-content/plugins/download-attachments/includes/download.php?id=6UiuLQE-s6P6OCTjooGvoA%2C%2C) · [Página de referencia](https://e5450.com/soft/intel-flash-programming-tool/) | Lectura y escritura del chip flash en esta plataforma |

Si caduca la descarga del foro, abre la publicación y despliega «Скрытый текст». Busca el nombre exacto. El adjunto alternativo de 48 MHz queda fuera de esta prueba. El ZIP contenía el BIN de 16.384 KiB, un texto de instrucciones y V3_MOF. Este último componente adicional no se usó para detectar el TPM. El autor advierte de bloqueos en POST 79 con UPT.

**Riesgo de dejar la placa sin arranque.** La imagen procede de otro modelo. La coincidencia del identificador X99-F8 en Windows no certifica que funcione en otra X99-TF. Esta experiencia se limita a DDR4. No extrapolar a DDR3, TF-Q o GAMING V6.0. El firmware modificado se ejecuta antes del sistema operativo y requiere confiar en su autor. Los enlaces apuntan a terceros. No se han autenticado los binarios ni se redistribuyen copias.

## Controladores oficiales para Windows

[Catálogo de Huananzhi X99-TF](https://www.huananzhi.com/en/list_6/33.html) · Pestaña BIOS/Driver Download. Comprobar dispositivo, revisión y sistema antes de instalar. Los enlaces siguientes corresponden al catálogo del fabricante, sin prueba individual de los paquetes.

| Paquete | Uso |
|---|---|
| [Chipset](https://www.huananzhi.com/attach/Drive/X99-TFDrive/X99-TFChipset.rar) | Identificación de dispositivos de la plataforma |
| [LAN](https://www.huananzhi.com/attach/Drive/X99-TFDrive/X99-TFLAN.rar) | Red cableada |
| [USB 3.0](https://www.huananzhi.com/attach/Drive/X99-TFDrive/X99-TFUSB3.0.rar) | Controladora USB compatible |
| [Audio ALC897](https://www.huananzhi.com/attach/Drive/897AudioDrive/897Audio.rar) | Solo para ese códec |
| [Intel RST](https://www.huananzhi.com/attach/Drive/X99-TFDrive/X99-TFIRST.rar) | Almacenamiento compatible |
| [RAID](https://www.huananzhi.com/attach/Drive/X99RAIDDrive/X99RAID%20Drive.rar) | Instalaciones RAID compatibles |

Windows 10 incluye un controlador para TPM. No se identificó un controlador especial para el mod. Evita instalar todo el catálogo o cambiar el modo SATA para corregir un fallo de detección en la BIOS. El fabricante también lista BIOS de 30/08/2022 y 16/09/2022. Son archivos distintos del mod.

## Registro de la operación realizada

Antes de cualquier escritura, conservar los datos, la clave de recuperación de cifrado y una copia de la flash fuera del equipo. Preparar un método de recuperación SPI compatible con el chip y su tensión. Si no se conoce la compatibilidad, detenerse. Usar alimentación estable.

Con la utilidad completa extraída en C:\FPT, estas órdenes permiten identificar el chip y leerlo. Usar un nombre nuevo si ya hay una copia.

```powershell
Set-Location C:\FPT
.\fptw64.exe -i
.\fptw64.exe -d copia_original.bin
(Get-Item .\copia_original.bin).Length
Get-FileHash .\copia_original.bin -Algorithm SHA256
```

En este chip una lectura completa debe ocupar **16.777.216 bytes**. Contrastar dos lecturas independientes y guardar la copia en otro soporte. El hash sirve para comprobar que la copia se conserva intacta. Si falla la lectura, hay diferencias sin explicar o la región está protegida, no forzar la operación.

> **Registro histórico de escritura.** Esta orden modifica el firmware y puede inutilizar la placa. Se reproduce para identificar exactamente qué se hizo en el equipo documentado.

` .\fptw64.exe -bios -f .\X99-CD4-GAMING_X9CD4002_for-F8.bin `

La pantalla registró **8192 KB** verificados en la región BIOS, aunque el archivo completo ocupaba 16 MiB. Se mostraron avisos de regiones PDR y GbE ausentes. El resultado final fue «The data is identical» y «FPT Operation Passed». Esto confirma la escritura de esa región. La compatibilidad del firmware con el hardware se evalúa aparte. Si el equipo deja de pasar el POST, conservar el original y recurrir a recuperación SPI cualificada.
