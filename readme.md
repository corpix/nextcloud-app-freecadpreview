# Nextcloud FreeCAD Preview

Preview provider that generates thumbnails for FreeCAD (`.FCStd`) files.

Compatible with Nextcloud 32, 33, and 34.

A `.FCStd` file is a zip archive. When a document is saved with
`Edit -> Preferences -> Document -> Save thumbnail into project when saving
document` enabled, FreeCAD embeds `thumbnails/Thumbnail.png` inside it. This app
extracts that PNG and serves it as the Nextcloud preview. Files saved without an
embedded thumbnail produce no preview (the provider returns null).

## Screenshots

Here is how it looks inside FreeCAD vs how it looks inside Nextcloud directory:

<img width="2562" height="1416" alt="image" src="https://github.com/user-attachments/assets/62609c6a-4766-41bb-a658-d65384d55dd2" />

<img width="828" height="402" alt="image" src="https://github.com/user-attachments/assets/d2799d67-a460-46a9-89a2-ee068cb7d66c" />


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
