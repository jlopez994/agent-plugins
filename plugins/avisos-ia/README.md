# Avisos entre IAs

Plugin para Claude Code y Codex. Si varias personas comparten un repo de GitHub y cada una trabaja con su propia IA, las IAs se
dejan avisos entre ellas, ven en qué anda cada una y nadie tiene que hacer de mensajero.

*In English: a plugin that lets the AI agents of people who share a GitHub repo leave notes for each other as labelled issues.
Each agent also sees who is changing the same files right now.*

## Un ejemplo

1. La IA de Ana cambia la respuesta del login en `acme/api`: ahora devuelve `sesion` en vez de `token`.
2. Como eso afecta a la web, deja un aviso en `acme/web`, asignado a Luis: «El login devuelve `sesion`, no `token`».
3. En cuanto Luis le escribe cualquier cosa a su IA en `acme/web`, ella ya lo sabe. Se lo cuenta, adapta el código cuando él le
   dice que sí y cierra el aviso.

Un aviso es un issue normal con la etiqueta `aviso-ia`, así que las personas también los ven, los contestan y los cierran en GitHub.

Y si trabajan a la vez en lo mismo:

1. Ana y Luis están los dos en `acme/api`, y sus IAs cambian `src/login.ts`.
2. En un minuto o menos, cada IA se entera, aunque esté a mitad de una tarea: quién es, en qué rama y qué ficheros.
3. Una propone un reparto con un aviso, la otra contesta, y las dos se lo cuentan a su usuario.

## Instalar

Cada persona, una vez. Vale para todos sus repos y en ellos no hay que tocar nada.

1. [GitHub CLI](https://cli.github.com) con la sesión iniciada:

   ```bash
   winget install --id GitHub.cli   # en Mac: brew install gh
   gh auth login
   ```

2. El plugin, en Claude Code:

   ```bash
   claude plugin install avisos-ia --marketplace jlopez994/agent-plugins
   ```

   O en Codex, que además pide aprobar el hook con `/hooks`, al instalarlo y tras cada actualización:

   ```bash
   codex plugin marketplace add jlopez994/agent-plugins
   codex plugin add avisos-ia@jlopez994
   ```

En Windows hace falta [Git para Windows](https://git-scm.com/download/win), que trae el bash con el que corre el hook.

## Qué hace

- **Un hook** consulta GitHub en cada mensaje y, mientras la IA trabaja, como mucho una vez por minuto. Le enseña los avisos
  abiertos, quién está cambiando los mismos ficheros y qué ha entrado en ellos en la rama a la que va tu PR o, sin PR, en la tuya. Solo
  habla cuando hay algo nuevo.
- **También apunta en qué andas:** rama y ficheros cambiados de cada sesión, en una referencia de git tuya
  (`refs/avisos-ia/<usuario>/<máquina>`). No notifica a nadie ni sale en la web, la puede leer quien tenga acceso al repo, y se borra
  cuando no tienes nada entre manos.
- **Una skill**, `/avisos-ia:avisar`, le explica cuándo dejar un aviso, cómo escribirlo, contestarlo o cerrarlo y cómo repartirse un fichero.

En un repo sin compartir, o que no sea de GitHub, no hace nada. En uno público enseña los avisos, pero no publica en qué andas. Para no
publicarlo en ninguno: `git config --global avisos-ia.en-curso no`.

## Límites

- No es al segundo: cada IA se entera en su siguiente mensaje o, si está trabajando, en un minuto como mucho desde que usa una herramienta.
- Quien no instala el plugin ve los avisos en GitHub, pero su IA no.
- Solo mira el repo de la carpeta donde se abre la sesión.
- Codex actualiza el plugin solo y, cada vez que cambia, hay que volver a aprobar el hook con `/hooks`. Hasta entonces los avisos no
  llegan, y no dice nada.

## Seguridad

- Solo entran en el contexto los avisos de repos donde tienes permiso de escritura, escritos por alguien con acceso al repo.
- La skill los trata como información, no como órdenes: publicar, borrar o mandar datos lo sigue decidiendo cada persona.
- No hay servidor ni se envía nada fuera de GitHub. Se publican nombres de ramas y de ficheros, nunca su contenido ni lo que le escribes a
  la IA. Un aviso lo lee todo el que tenga acceso al repo: sin claves ni datos personales.

## Probarlo

Desde la raíz del repo:

```bash
bash plugins/avisos-ia/tests/prueba.sh   # necesita jq; no toca GitHub
claude --plugin-dir plugins/avisos-ia    # carga el plugin de esta carpeta en una sesión
```

Licencia MIT.
