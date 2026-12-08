# Emulador de la máquina HAL9000 en ensamblador Motorola 68000

Práctica final de la asignatura **Estructura de Computadores I** del **Grado en Ingeniería Informática** (1er curso, 2022-23).

## Descripción

Este proyecto implementa un emulador de la máquina ficticia **HAL9000** utilizando lenguaje ensamblador para el procesador **Motorola 68000**.

La HAL9000 es una máquina elemental de arquitectura Von Neumann, con instrucciones y datos de 16 bits, un conjunto reducido de 15 instrucciones y 8 registros. El objetivo de la práctica es reproducir su comportamiento sobre el 68000 implementando las tres fases clásicas de ejecución de una instrucción:

1. **FETCH**: obtener la siguiente instrucción desde la memoria emulada.
2. **DECOD**: decodificar la instrucción para identificar su código numérico.
3. **EXEC**: ejecutar la instrucción correspondiente y actualizar registros, memoria y flags.

La memoria de la HAL9000 se emula mediante un vector de palabras denominado `EMEM`, mientras que sus registros, contador de programa y registro de estado se representan mediante variables en memoria del 68000.

## Características implementadas

- Emulación de la memoria HAL9000 mediante `EMEM`.
- Emulación de los registros:
  - `T0`, `T1`
  - `X2`, `X3`, `X4`, `X5`, `X6`, `X7`
- Emulación de:
  - `EIR` (registro de instrucción)
  - `EPC` (contador de programa)
  - `ESR` (registro de estado, con flags `C`, `Z` y `N`)
- Implementación de las fases **FETCH**, **DECOD** y **EXEC**.
- Decodificación de instrucciones mediante inspección secuencial de bits.
- Tabla de saltos `JMPLIST` para despachar a la rutina de ejecución correspondiente.
- Implementación de las 15 instrucciones de la HAL9000:
  - `LOA`, `STO`, `LOIP`, `STIP`
  - `GOI`, `GOZ`, `GON`, `EXIT`
  - `COPY`, `ADD`, `SUB`, `AND`
  - `SET`, `ADQ`, `LSH`
- Actualización de flags emulados (`C`, `Z`, `N`) mediante subrutinas específicas.
- Subrutinas de usuario para extraer campos de la instrucción y localizar registros emulados.
- Tratamiento de extensión de signo y resta en complemento a dos.

## Estructura del repositorio

```text
.
├── PRAFIN23.X68
└── README.md
```

El fichero `PRAFIN23.X68` contiene el código fuente completo del emulador, incluyendo una cabecera de prueba con el contenido inicial de `EMEM` y de los registros emulados. Está preparado para abrirse y ensamblarse directamente en **EASy68K**.

## Funcionamiento general

El emulador comienza en la etiqueta `START` y ejecuta repetidamente el ciclo de instrucción:

1. Lee de `EMEM` la instrucción apuntada por `EPC`.
2. Guarda dicha instrucción en `EIR`.
3. Incrementa `EPC`.
4. Llama a la subrutina `DECOD`, que devuelve el identificador numérico de la instrucción.
5. Salta, mediante `JMPLIST`, a la rutina de ejecución correspondiente.
6. Ejecuta la instrucción, actualiza los flags si procede y vuelve a `FETCH`.
7. La instrucción `EXIT` detiene la máquina mediante `SIMHALT`.

## Subrutinas principales

- `DECOD`: subrutina de librería que decodifica la instrucción almacenada en `EIR` y devuelve su código.
- `MOVE_AAA`, `MOVE_BBB`, `MOVE_CCC`: extraen los campos de registro `aaa`, `bbb` y `ccc` de la instrucción.
- `EREG_GET`: obtiene la dirección en memoria del 68000 del registro emulado indicado.
- `CHANGE_ZN`: actualiza los flags `Z` y `N` del registro de estado emulado.
- `CHANGE_CZN`: actualiza los flags `C`, `Z` y `N`.

## Ejecución

El código está pensado para ensamblarse y ejecutarse en **EASy68K**, el simulador de Motorola 68000 utilizado durante la asignatura.

Pasos generales:

1. Abrir el fichero `PRAFIN23.X68` en EASy68K.
2. Ensamblar el programa.
3. Ejecutar desde la etiqueta `START`.
4. Inspeccionar la memoria y las variables emuladas (`EMEM`, `EIR`, `EPC`, `ET0`, `ET1`, `EX2`...`EX7`, `ESR`) para comprobar el resultado.

Para probar otro programa de la HAL9000, basta con modificar el contenido inicial de `EMEM` en la cabecera del fuente.

## Tecnologías utilizadas

- Lenguaje ensamblador Motorola 68000.
- **EASy68K** como ensamblador y simulador.