# Nextcloud FreeCAD Preview

Preview provider that generates thumbnails for FreeCAD (`.FCStd`) files.

A `.FCStd` file is a zip archive. When a document is saved with
`Edit -> Preferences -> Document -> Save thumbnail into project when saving
document` enabled, FreeCAD embeds `thumbnails/Thumbnail.png` inside it. This app
extracts that PNG and serves it as the Nextcloud preview. Files saved without an
embedded thumbnail produce no preview (the provider returns null).

## Development

```
nix develop
```

This gives a shell with PHP (including the `zip` and `gd` extensions) and
Composer.

## Installation

Place this directory in the Nextcloud `apps` (or `apps-extra`) directory as
`freecadpreview`, then enable it:

```
occ app:enable freecadpreview
```

## Mimetype mapping

Nextcloud detects `.FCStd` by content as `application/zip`, so the extension must
be mapped before the provider can match. Add to
`config/mimetypemapping.json`:

```json
{
    "fcstd": ["application/x-extension-fcstd"]
}
```

then refresh the database:

```
occ maintenance:mimetype:update-db
```

To enable the provider, add its mimetype to `enabledPreviewProviders` in
`config.php` (the provider regex is `/application\/x-extension-fcstd/`), and
regenerate previews for existing files with:

```
occ preview:generate-all
```
