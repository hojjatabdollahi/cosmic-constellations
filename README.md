COSMIC Constellations
=====================

A catalog of theme bundles for the COSMIC™ desktop, shown in COSMIC Store.

Each theme lives in its author's own git repository. This repository only holds a small pin file per theme that says which commit to publish.

## Adding a theme

1. In your theme's repository, export the theme from Settings -> Desktop -> Appearance and keep its `<id>.metainfo.xml`, `config/` and `data/` together, either at the root or in a folder (e.g. one folder for light and one folder for dark variant if your theme supports it).
   Give it your own id, such as `io.github.you.my-theme`. IMPORTANT: make sure to rename the metainfo file and and the `<id>` tag inside it to match. Push, and note the commit.
2. In this repository, add `bundle/<id>/<id>.xml`:

   ```xml
   <bundle id="io.github.you.my-theme">
     <!-- commit is the full hash, path is only for a theme kept in a folder, and not the root -->
     <source type="git"
             url="https://github.com/you/my-theme"
             commit="0123456789abcdef0123456789abcdef01234567"
             path="light"/>
     <developer id="io.github.you">
       <name>Your Name</name>
     </developer>
     <project_license>GPL-3.0-or-later</project_license>  <!-- an SPDX expression -->
     <screenshots>  <!-- optional, each image must be a valid https URL -->
       <screenshot type="default">
         <image>https://example.com/screenshot.png</image>
       </screenshot>
     </screenshots>
   </bundle>
   ```

3. Check it locally with `just build <id>`, then open a pull request. CI builds every pin your pull request adds or changes.

To publish a new version, open a pull request that changes `commit`. To withdraw a theme, delete its `bundle/<id>/` folder.

## Licensing

The pin files and scripts here are licensed under the [GNU General Public License, version 3](LICENSE.md). Each theme keeps its own license, stated in its pin's `<project_license>`.
