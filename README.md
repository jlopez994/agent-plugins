# Plugins de jlopez994

Mis plugins para Claude Code y Codex. El marketplace se añade una vez y de ahí se instala cualquiera.

*In English: my plugins for Claude Code and Codex. Add the marketplace once, then install any of them.*

| Plugin | Qué hace |
|---|---|
| [`avisos-ia`](plugins/avisos-ia) | Las IAs de quienes comparten un repo de GitHub se dejan avisos y se enteran de si están cambiando los mismos ficheros |

## Instalar

En Claude Code:

```bash
claude plugin install avisos-ia --marketplace jlopez994/agent-plugins
```

En Codex:

```bash
codex plugin marketplace add jlopez994/agent-plugins
codex plugin add avisos-ia@jlopez994
```

Con el marketplace ya añadido, para instalar otro o actualizar:

```bash
claude plugin marketplace update jlopez994
claude plugin install <plugin>@jlopez994
claude plugin update <plugin>@jlopez994
```

## Añadir un plugin

1. Carpeta `plugins/<nombre>/` con su `.claude-plugin/plugin.json` y su README. Si tiene lógica, también `tests/prueba.sh`, que el CI
   pasa en Linux y Windows.
2. Su entrada en `.claude-plugin/marketplace.json`, con `"source": "./plugins/<nombre>"`, y su fila en la tabla de arriba.
3. `claude plugin validate --strict .` y `claude plugin validate --strict plugins/<nombre>`.

Al cambiar un plugin, sube `version` en su `plugin.json`: sin eso no se actualiza en Claude Code. En Codex cualquier cambio en la
carpeta de un plugin, también en su README, obliga a todos a volver a aprobar sus hooks: mejor pocos cambios y juntos.

Aquí todo es público, también el historial, los PRs y los issues: nada de claves ni nombres de proyectos privados.
