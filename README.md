<div align="center">

[English](README.en.md) · **Español**

# FloatBar

**La barra de menú de tu Mac, pegada a la ventana que estás usando.**

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)
![Estado: beta](https://img.shields.io/badge/estado-beta-yellow)
![Licencia MIT](https://img.shields.io/badge/licencia-MIT-green)

| Antes | Después |
| --- | --- |
| ![Antes: la barra del sistema, lejos de la ventana](docs/before.png) | ![Después: FloatBar sobre la ventana](docs/after.png) |

</div>

---

## Qué hace

La **barra de menú** de macOS está siempre pegada arriba y el notch puede tapar menús. **FloatBar** muestra los menús de la app activa en una **barra flotante sobre su ventana**, la sigue y esquiva el notch.

## Características

- [ ] Sigue a la ventana enfocada, con animaciones suaves
- [ ] Ejecuta las opciones reales del menú de la app
- [ ] Compatible con notch, con menú `»` para lo que no cabe
- [ ] Wi‑Fi, batería, Centro de control y hora integrados

## Instalación

Requiere macOS 13+ y Swift 5.9+ (`xcode-select --install`).

```bash
git clone https://github.com/TU_USUARIO/FloatBar.git
cd FloatBar
swift run
```

Deja la terminal abierta mientras lo usas. Para pararlo: `Ctrl + C`.

### Con Visual Studio Code

También puedes ejecutarlo desde VS Code:

1. Abre la carpeta `FloatBar` (*File › Open Folder*).
2. Instala la extensión **Swift**.
3. Abre el terminal integrado (``Ctrl + ` ``) y ejecuta `swift run`.
4. Da el permiso de Accesibilidad a **Visual Studio Code** (ver abajo), ciérralo con `Cmd + Q`, ábrelo de nuevo y vuelve a ejecutar.

## Permiso

FloatBar necesita **Accesibilidad** para leer los menús de otras apps.

1. Pulsa **Abrir Ajustes del Sistema** cuando te lo pida.
2. Activa tu terminal (o VS Code) en *Privacidad y seguridad › Accesibilidad*.
3. Cierra esa app con `Cmd + Q`, ábrela de nuevo y ejecuta `swift run`.

## Consejo: oculta la barra del sistema

*Ajustes del Sistema › Centro de control › Ocultar y mostrar automáticamente la barra de menús › **Siempre***

## Solución de problemas

- **¿No sale la barra?** Revisa el permiso y reinicia la terminal. Se oculta con ventanas en pantalla completa, minimizadas o pegadas arriba.
- **¿Menús vacíos?** Algunas apps (Electron, Java) no exponen bien sus menús.
- **¿Los iconos de estado no hacen nada?** Esa parte es experimental.

## Privacidad

**NO** usa internet, **NO** recopila datos. Solo lee la estructura de los menús y la posición de la ventana.

## Hoja de ruta

- [ ] Modo para ventanas pegadas arriba
- [ ] Iconos de apps de terceros
- [ ] Ajustes y `.app` firmada

## Contribuir

Fork, rama, `swift build` y pull request. Al reportar un fallo, indica tu versión de macOS y la app que falla.

## Licencia

[MIT](LICENSE)