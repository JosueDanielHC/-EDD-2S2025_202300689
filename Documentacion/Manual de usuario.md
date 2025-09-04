# Manual de Usuario — **Funcionalidad “Comunidades” (ROOT)**

**Proyecto:** EDDMail – Fase 1
**Tecnología:** Object Pascal (Lazarus 4.2) sobre **Debian GNU/Linux**, interfaz **GTK** y reportes con **Graphviz**.

---

## Índice

* [1) ¿Qué es “Comunidades”?](#1-qué-es-comunidades)
* [2) Requisitos previos](#2-requisitos-previos)
* [3) Acceso como ROOT](#3-acceso-como-root)
* [4) Pantalla Comunidades (vista general)](#4-pantalla-comunidades-vista-general)
* [5) Crear una Comunidad](#5-crear-una-comunidad)
* [6) Carga masiva de usuarios (JSON)](#6-carga-masiva-de-usuarios-json)
* [7) Agregar usuario a una comunidad](#7-agregar-usuario-a-una-comunidad)
* [8) Reporte de Comunidades (Graphviz)](#8-reporte-de-comunidades-graphviz)
* [9) Mensajes y estados comunes (cheatsheet)](#9-mensajes-y-estados-comunes-cheatsheet)
* [10) Flujo recomendado (paso a paso)](#10-flujo-recomendado-paso-a-paso)
* [11) Formato del archivo JSON (detalle)](#11-formato-del-archivo-json-detalle)
* [12) Reportes del enunciado (contexto)](#12-reportes-del-enunciado-contexto)
* [13) Consejos y resolución de problemas](#13-consejos-y-resolución-de-problemas)
* [14) Compatibilidad y créditos](#14-compatibilidad-y-créditos)
* [Anexo A — Estructuras internas relacionadas](#anexo-a--estructuras-internas-relacionadas)

---

## 1) ¿Qué es “Comunidades”?

**Comunidades** es una extensión para el **usuario ROOT** que permite crear grupos (comunidades) y asignarles usuarios. Un usuario puede pertenecer a **una o varias** comunidades. Esta pantalla se habilita mediante un **botón extra en la vista ROOT** llamado **"Comunidades"**.

**Casos de uso típicos:**

* Crear una comunidad para un equipo (p. ej., *Investigación*).
* Cargar usuarios desde un JSON y luego asignarlos a la comunidad.
* Generar un **reporte gráfico** (PNG) de las comunidades y sus miembros con **Graphviz**.

---

## 2) Requisitos previos

* **Sistema operativo:** Debian (o derivado compatible).
* **IDE:** Lazarus 4.2.
* **GUI:** GTK (LCLWidgetType = gtk2/gtk3 según instalación).
* **Reportes:** Graphviz instalado (para convertir archivos DOT a PNG).

> **Instalación rápida (Debian/Ubuntu):**
>
> ```bash
> sudo apt update && sudo apt install graphviz
> ```

---

## 3) Acceso como ROOT

1. Inicie **EDDMail** (aplicación de escritorio).
2. En la pantalla de **login**, ingrese las credenciales de ROOT:

   * **Email:** `root@edd.com`
   * **Password:** `root123`
3. Al ingresar verá la **vista ROOT** con herramientas de administración. Entre ellas, el botón **Comunidades**.

> **Nota:** Las credenciales pueden variar si el jurado/docente define otras para evaluar. Use las de su build.

---

## 4) Pantalla **Comunidades** (vista general)

Al pulsar **Comunidades** desde ROOT, se abre un formulario dedicado con controles típicos (pueden variar en su rótulo exacto, según su build):

* **Campos y controles principales**

  * `edtNombreComunidad` – campo de texto para el nombre de la comunidad.
  * `btnCrearComunidad` – crea la comunidad con el nombre escrito.
  * `comboboxComunidad` – lista de comunidades existentes (se refresca al crear/cargar).
  * `edtCorreo` – email del usuario a agregar a la comunidad.
  * `btnAgregar` – agrega el usuario (por email) a la comunidad seleccionada.
  * `btnCargaMasiva` – selecciona un archivo JSON y carga usuarios.
  * `btnVolver` – regresa a la vista ROOT.

* **Comportamiento de la ventana**

  * Al **crear/mostrar**: inicializa estructuras y **refresca** el `comboboxComunidad`.
  * Al **cerrar**: no se destruye, solo se **oculta** (CloseAction = `caHide`) para permitir volver desde ROOT.

* **Navegación**

  * **Volver**: `btnVolver` muestra ROOT y oculta Comunidades.

---

## 5) Crear una **Comunidad**

1. Escriba el **nombre** en `edtNombreComunidad`.
2. Presione **Crear Comunidad** (`btnCrearComunidad`).
3. Posibles resultados:

   * **Nombre vacío:** se solicita ingresar un nombre.
   * **Sistema no inicializado:** se pide reintentar (o verificar inicialización en el *main*).
   * **Duplicada:** si ya existe una comunidad con ese nombre, se advierte y se selecciona el texto para corrección.
   * **Éxito:** *“Comunidad "<nombre>" creada exitosamente.”*
     Se **actualiza** el `comboboxComunidad` y queda **seleccionada** la nueva comunidad.

**Sugerencias de nombre:** use nombres cortos y claros (p. ej., `ComitéQA`, `Equipo_Azul`).

---

## 6) **Carga masiva** de usuarios (JSON)

Use **`btnCargaMasiva`** para seleccionar un archivo `.json` con el arreglo `usuarios`. El cuadro de diálogo se crea bajo demanda y se reutiliza en ejecuciones posteriores.

**Flujo:**

1. Clic en **Carga masiva** → abrir **diálogo de archivo**.
2. Seleccione el archivo `.json` → **Aceptar**.
3. El sistema **lee y valida** el contenido; si procede, **agrega/actualiza** la lista global de usuarios.
4. Se **refresca** el `comboboxComunidad` (si aplica).

**Manejo de errores comunes:**

* Archivo inexistente o no accesible → mensaje descriptivo.
* JSON mal formado o sin clave `usuarios` → mensaje de formato inesperado.
* Excepciones de lectura → mensaje con detalle.

> **Consejo:** Mantenga el archivo JSON en una carpeta del proyecto (ej. `persistence/`), versionado en Git.

---

## 7) **Agregar usuario** a una comunidad

1. Seleccione la **comunidad** en `comboboxComunidad`.
2. Escriba el **email** del usuario (debe existir en la **lista global** cargada).
3. Presione **Agregar** (`btnAgregar`).

**Validaciones y mensajes:**

* **Email vacío:** se solicita ingresar un email y se enfoca el campo.
* **Comunidad no seleccionada:** se solicita elegir una.
* **Sistema/estructuras no inicializadas:** se informa y se sugiere reintentar o revisar inicialización.
* **Comunidad no existe:** puede haberse eliminado; el combo se **refresca**.
* **Usuario no cargado:** recuerde **cargar masivamente** antes de asignar.
* **Éxito:** *“Usuario agregado exitosamente… Total miembros: N”*.
* **No agregado:** causas probables: ya pertenece a la comunidad o datos inválidos.

> **Tip:** Use el **email** como clave de búsqueda primaria para minimizar duplicidad.

---

## 8) **Reporte de Comunidades** (Graphviz)

La opción de **reporte** genera un **.dot** y lo convierte a **.png** mediante Graphviz.

**Rutas por defecto (ejemplo):**

* **Directorio de salida:**

  ```
  /home/edd/Desktop/[EDD]2S2025_202300689_2/REPORTES -COMUNIDADES/
  ```
* **Archivos generados:**

  ```
  comunidades.dot
  comunidades.png
  ```

**Características del grafo:**

* Orientación **izquierda → derecha** (`rankdir=LR`).
* Cada **comunidad** aparece como nodo que **enlaza** a sus **miembros** (usuarios).
* Etiquetas con nombre legible; se escapan caracteres especiales cuando aplica.

> **Verificación rápida:** Abra `comunidades.png` y confirme que todas las comunidades y sus miembros se vean enlazados correctamente.

---

## 9) Mensajes y estados comunes (cheatsheet)

**Carga JSON**

* *"Archivo no encontrado"*, *"Error al cargar JSON"*, *"Formato JSON inesperado"*, *"El JSON no contiene 'usuarios'"*
* *"Carga masiva exitosa. N usuarios procesados."*

**Crear comunidad**

* *"Ingrese un nombre"*, *"Sistema no inicializado"*, *"Ya existe la comunidad"*, *"Comunidad creada exitosamente"*

**Agregar usuario**

* *"Ingrese un email"*, *"Seleccione comunidad"*, *"Sistema no inicializado"*, *"La comunidad no existe"*, *"Usuario no cargado"*, *"Agregado exitosamente"*, *"Ya pertenece"*

---

## 10) Flujo recomendado (paso a paso)

1. **Entrar como ROOT** → `root@edd.com` / `root123`.
2. Abrir **Comunidades**.
3. **Cargar usuarios** desde JSON (si aún no lo ha hecho).
4. **Crear** la comunidad (p. ej., *Investigación*).
5. **Agregar** usuarios por **email** a esa comunidad.
6. **Generar reporte** → revisar `comunidades.png`.

---

## 11) Formato del archivo **JSON** (detalle)

El sistema espera un objeto con la clave **`usuarios`** que contenga un **arreglo** de objetos. Campos recomendados por entrada:

* `id` (numérico)
* `nombre` (string)
* `usuario` (string)
* `email` (string)
* `telefono` (string o numérico en string)
* `password` (string, **opcional**; si falta, se puede asumir vacío)

**Ejemplo mínimo válido:**

```json
{
  "usuarios": [
    {
      "id": 1,
      "nombre": "Luis Garcia",
      "usuario": "auxluis",
      "email": "aux-luis@edd.com",
      "telefono": "12345678",
      "password": "1234"
    }
  ]
}
```

> **Buenas prácticas:** validar unicidad por `email`; normalizar a minúsculas; sanear espacios en blanco.

---

## 12) Reportes del enunciado (contexto)

Además del **Reporte de Comunidades**, el enunciado suele solicitar otros reportes (Usuarios, Relaciones, Recibidos, Papelera, Programados, Contactos). La **pantalla Comunidades** se integra como funcionalidad **extra del ROOT**, alineada con la lógica general de reportes.

---

## 13) Consejos y resolución de problemas

* **No veo mi comunidad en el combo:** crear/refrescar; cierre/abra la pantalla de Comunidades.
* **“Usuario no cargado” al agregar:** ejecute **Carga masiva** con un JSON válido.
* **Errores al leer JSON:** confirme ruta, permisos y formato (clave `usuarios`).
* **Graphviz no genera PNG:** verifique instalación (`dot -V`), y que las rutas de salida existan.
* **Permisos en Linux:** si exporta fuera de su HOME, revise permisos de escritura.

---

## 14) Compatibilidad y créditos

* **SO:** Debian GNU/Linux (probado).
* **IDE:** Lazarus 4.2.
* **GUI:** GTK.
* **Reportes:** Graphviz.
* **Créditos:** Implementación grupal EDDMail – Fase 1 (módulo extra de ROOT: **Comunidades**).

---

## Anexo A — Estructuras internas relacionadas

* **Lista global de usuarios:** búsqueda por `email`/`id`, alta desde JSON, validaciones básicas.
* **Estructura de comunidades:** alta de comunidad, asignación de miembros, contabilización.
* **Generación de DOT (Graphviz):** armado de nodos y aristas, `rankdir=LR`, escritura de archivos y conversión a PNG.

> **Nota final:** Este manual documenta la funcionalidad **“Comunidades”** del usuario ROOT en EDDMail, desarrollada en **Object Pascal (Lazarus 4.2)** sobre **Debian**, con reportes en **Graphviz**. Adapte los nombres exactos de botones/campos si en su build difieren de los sugeridos aquí.
