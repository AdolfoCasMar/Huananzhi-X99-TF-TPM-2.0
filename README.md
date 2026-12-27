# TPM 2.0 y arranque seguro en una Huananzhi X99-TF

**Resultado del montaje** · La BIOS mostró `TPM20 Device Found`. El arranque seguro quedó activo. Tras varios bloqueos, Windows arrancó al terminar la reparación automática. Falta comprobar que el TPM esté listo en Windows y que el equipo arranque de forma estable en frío.

[▶ Vídeo del montaje · 40 s · MP4](https://raw.githubusercontent.com/AdolfoCasMar/Huananzhi-X99-TF-TPM-2.0/main/montaje-X99-TF.mp4) · [Esquema imprimible](esquema.pdf) · [BIOS modificada, FPT y controladores](DESCARGAS.md) · [Comprobación de Windows](comprobar.ps1)

## 1. Identificar el equipo antes de cambiar nada

La primera pista engañosa fue el nombre que daba Windows. La placa llevaba **X99-TF** impreso entre las ranuras PCIe, mientras que PowerShell devolvía **X99-F8**. Anota ambos datos. Para elegir firmware hay que comprobar también la revisión física, el tipo de memoria, el chip de audio y el controlador de la placa.

| Elemento | Equipo de esta prueba |
|---|---|
| Placa y memoria | HUANANZHI X99-TF, dos módulos Atermiter DDR4 (tipo 26) |
| BIOS inicial | AMI 5.11 del 28/10/2019, SMBIOS X99-F8 |
| Identificación de FPT | Intel C610 Series, W25Q128BV, EF4018, 16 MiB |
| Módulo externo | PCB verde MRS121C, JTPM Ver 2.0, LPC, 14 posiciones con una ausente |
| Adaptación | Cables individuales hasta DEBUG1, 10 posiciones con una ausente |

### Cómo reconocer el módulo de Amazon

[**Módulo TPM 2.0 de interfaz LPC de 14 pines, verde** · Amazon España · B0CNXR8D51](https://www.amazon.es/dp/B0CNXR8D51)

La referencia procede de la captura del pedido. En el título se lee «para Módulo Tpm 2.0 Cifrado Fuerte Interfaz LPC de 14 Pines». La ficha puede cambiar. Antes de comprar, compara las dos caras y la posición del hueco con tu módulo.

![Dibujo de ambas caras del módulo MRS121C](modulo.svg)

*Ilustración basada en las fotografías del montaje. No está a escala y no indica la numeración de los contactos.*

- **Cara del chip** · PCB verde con flecha junto al conector negro y la inscripción JTPM Ver:2.0.
- **Reverso** · Inscripciones MRS121C y 14-1Pin. MRS121C identifica la placa del módulo. La referencia exacta del circuito integrado requiere leer el encapsulado.
- **Conector** · Dos filas de siete posiciones. Verifica que la interfaz sea LPC y que el vendedor publique la misma distribución de señales.

En PowerShell, ejecuta cada línea por separado. El formato de lista evita que desaparezcan campos al combinar consultas.

```powershell
Get-CimInstance Win32_BaseBoard | Format-List Manufacturer,Product,Version
Get-CimInstance Win32_BIOS | Format-List SMBIOSBIOSVersion,ReleaseDate
Get-CimInstance Win32_PhysicalMemory | Format-Table SMBIOSMemoryType,PartNumber
Get-Disk | Where-Object IsBoot | Select-Object Number,PartitionStyle
```

Antes de tocar el firmware, abre **Win + R → msinfo32** y apunta el modo de BIOS y el estado de arranque seguro. Abre **tpm.msc**. Si ya hay TPM 2.0 listo y arranque seguro activo, aquí acaba la prueba. Si la BIOS ya ofrece Trusted Computing, comprueba el apartado 4 antes de plantear una actualización.

## 2. Adaptador LPC de 14 a 10 posiciones

> El esquema cruza dos referencias publicadas. Falta un registro pin a pin del montaje final que consiguió la detección. La alimentación del módulo es el punto pendiente más importante. No energices un adaptador basándote únicamente en esta tabla.

![Numeración de DEBUG1 y JTPM con las posiciones ausentes](conectores.svg)

En la placa, localiza **DEBUG1** junto a USB_SW. En la vista usada aquí la inscripción DEBUG1 se lee boca abajo, USB_SW queda a la derecha y el recuadro blanco marca el 1 abajo a la izquierda. En el módulo identifica el hueco 10. Mirar las soldaduras desde atrás invierte la orientación. Comprueba el extremo de cada hilo por continuidad con el adaptador aislado.

| DEBUG1 | Señal | JTPM de 14 posiciones | Qué revisar |
|---:|---|---:|---|
| 1 | +3,3 V | 4* | Alimentación principal según la tabla del vendedor |
| 2 | LRESET# | 3 | Reinicio |
| 3 | LCLK | 1 | Reloj LPC |
| 4 | LAD0 | 5 | Datos 0 |
| 5 | LFRAME# | 13 | Inicio de trama |
| 6 | LAD1 | 7 | Datos 1 |
| 7 | LAD3 | 11 | Atención al orden 3 y 2 |
| 8 | LAD2 | 9 | Aquí va una señal de datos |
| 9 | GND | 12 o 14 | Verificar masa común en el módulo |
| 10 | Ausente | — | Referencia mecánica |

**\* Por qué importa distinguir 2 y 4.** La ficha del módulo asigna 3,3 V de espera al 2 y alimentación principal al 4. Hay que determinar qué entrada alimenta realmente el chip de esa revisión. Con la placa desenchufada y el módulo suelto, contrasta cada entrada con la red VDD del chip identificado mediante su ficha técnica. Si no puedes identificarla, detente. Evita puentear ambas líneas. El 6 del módulo es SERIRQ, el 8 es 5 V y el 10 está vacío. El esquema de referencia deja esos tres sin conexión. **Unir los pines 8 entre sí expondría una línea de datos a una conexión incorrecta.**

1. Apaga, desenchufa la fuente y espera a que se apaguen los indicadores. Nunca midas resistencia o continuidad con tensión.
2. Prepara cables cortos, sin empalmes sueltos. Etiqueta los dos extremos por número. Los colores se repitieron en el prototipo.
3. Comprueba cada recorrido y descarta cruces entre hilos vecinos. Un polímetro por sí solo no identifica las cuatro líneas LAD ni confirma un reloj válido.
4. Aísla las partes metálicas y fija el módulo lejos de la gráfica y los ventiladores. Un LED rojo solo demuestra que el circuito del LED recibe energía.

[Esquema LPC de referencia](https://github.com/skodapilot/TPM2.0-10PIN-X99/blob/main/TPM2.0-10PIN%20SCH.PDF) · [Guía Old Rig Revive](https://oldrigrevive.com/lga-2011-3/tpm-2-0-on-chinese-x99-boards/) · [Vídeo de la adaptación](https://www.youtube.com/watch?v=rZNUc00-sb4) · [Referencia JTPM de MSI](https://download-2.msi.com/archive/mnu_exe/mb/M7C34v1.2-EURO.pdf#page=47)

El vídeo sirve para entender cómo se adapta por señales. Copiar posiciones de un módulo con otro número de contactos puede dañar la placa.

## 3. Arranque seguro

En el equipo de prueba aparecieron los menús tras el [cambio de firmware documentado aquí](DESCARGAS.md). Antes de cambiar el arranque, conserva una copia de los datos y la clave de recuperación de BitLocker fuera del PC. Si hay cifrado, suspende la protección para el mantenimiento y reanúdala cuando hayas validado el arranque.

1. Confirma que Windows ya inicia en UEFI, con disco GPT y **Windows Boot Manager**. Si aparece Legacy o MBR, resuelve primero la migración. Desactivar CSM a ciegas puede dejar el sistema sin arranque.
2. Entra en la BIOS con Supr. Si procede, en **Advanced → CSM Configuration** desactiva CSM tras comprobar la compatibilidad UEFI de la gráfica. Mantén Windows Boot Manager primero.
3. En **Security → Secure Boot**, selecciona Enabled. En nuestro caso seguía apareciendo **Setup / Not Active**. En Key Management la clave de plataforma PK tenía tamaño cero.
4. Solo si faltan las claves y usas el conjunto estándar de Windows, abre **Custom → Key Management → Enroll all Factory Default keys** y confirma la instalación. Evita sustituir claves propias o administradas. **Save all Secure Boot variables** exporta las variables a disco. Esa operación es independiente del TPM.
5. Vuelve a **Standard**, guarda con F10 y reinicia. Comprueba **System Mode User**, **Secure Boot Active** y **Vendor Keys Active**. En Windows, msinfo32 debe indicar «Estado de arranque seguro: Activada».

## 4. Cómo distinguimos detección y funcionamiento

En **Advanced → Trusted Computing → Security Device Support**, selecciona **Enable**, guarda y vuelve a entrar. La primera vez se leía **NO Security Device Found** y Windows tampoco lo encontraba. Más adelante la pantalla cambió a **TPM20 Device Found**. Estos eran los valores visibles en ese momento.

| Campo | Valor observado |
|---|---|
| Active PCR banks | SHA-1, SHA256 |
| Pending operation | None |
| Platform / Storage / Endorsement Hierarchy | Enabled |
| TPM2.0 UEFI Spec Version | TCG_2 |
| Physical Presence Spec Version | 1.3 |
| TPM 20 InterfaceType | TIS |
| Device Select | Auto |

Son valores de una captura. Mantén los bancos PCR y las jerarquías sin cambios durante el diagnóstico. Evita **Clear TPM** porque puede afectar al acceso a datos cifrados.

## 5. Si Windows se queda congelado

| Síntoma | Siguiente comprobación |
|---|---|
| LED encendido y BIOS sin dispositivo | Revisar la orientación, alimentación, reset y continuidad con el equipo desconectado. Los drivers de Windows aún no intervienen. |
| Bloqueo en el logo HUANANZHI | Anotar el código POST y el último cambio. En este caso desactivar Security Device Support recuperaba el arranque. Tener la clave de BitLocker antes de cambiarlo. |
| Aparece el logo de Windows y se congela | Si se ofrece reparación automática, dejarla terminar. Evitar encadenar apagados forzados. Registrar si se reproduce en frío y al reiniciar. |
| BIOS detecta y Windows no | Revisar Dispositivos de seguridad en el Administrador de dispositivos y los eventos TPM en el registro Sistema. Anotar los códigos antes de instalar nada. |

La reparación automática terminó y Windows abrió el escritorio. No pudimos aislar la causa del bloqueo. Un arranque correcto por sí solo tampoco certifica la compatibilidad con torneos.

## 6. Validación final

Abre Windows PowerShell como administrador. Puedes revisar [comprobar.ps1](comprobar.ps1) y pegar sus líneas en la consola. Solo realiza consultas locales.

- [ ] En tpm.msc figura «El TPM está listo para usarse» y versión de especificación **2.0**.
- [ ] Get-Tpm devuelve **TpmPresent** y **TpmReady** en True.
- [ ] Confirm-SecureBootUEFI devuelve True.
- [ ] Repetir tras dos arranques en frío y un reinicio sin bloqueos. Verificar de nuevo el estado del cifrado.

Para aportar resultados abre una incidencia con revisión de placa, CPU, DDR3 o DDR4, BIOS, referencia del módulo, tabla de conexiones y punto exacto del fallo. Oculta nombres, números de serie, direcciones MAC y claves de recuperación. Nunca publiques un volcado de tu BIOS.

[Microsoft · Get-Tpm](https://learn.microsoft.com/powershell/module/trustedplatformmodule/get-tpm) · [Microsoft · Confirm-SecureBootUEFI](https://learn.microsoft.com/powershell/module/secureboot/confirm-securebootuefi)