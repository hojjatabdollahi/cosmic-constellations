Cosmic Constellations
====================

## Adding your Constellation

- Create a GitHub repository for your themes, using [this repository](https://github.com/pop-os/system76-constellations) as a reference
- Export your theme from Settings -> Desktop -> Appearance -> Edit to a file named `com.github.UserName.RepoName.ThemeName.zip` replacing `UserName` with your GitHub username, `RepoName` with the name of your GitHub repository, and `ThemeName` with the name of the theme. `com.github.UserName.RepoName.ThemeName` becomes the theme's id, and the export writes it into the metainfo file for you.
- Unzip the theme to your repository, keeping its `<id>.metainfo.xml`, `config/` and `data/` together, either at the root or in a folder. Use [this folder](https://github.com/pop-os/system76-constellations/tree/master/SethStormR/rocket-red-dark) as a reference. Push, and note the commit.
- Make a pull request adding a manifest for your theme to our cosmic-constellations repository using [this constellation](https://github.com/pop-os/cosmic-constellations/blob/master/bundle/com.system76.constellations.rocket-red-light/com.system76.constellations.rocket-red-light.xml) as a reference. 

   ```xml
   <bundle id="com.github.UserName.RepoName.ThemeName">
     <!-- commit is the full hash, path is only for a theme kept in a folder, and not the root -->
     <source type="git"
             url="https://github.com/UserName/RepoName"
             commit="0123456789abcdef0123456789abcdef01234567"
             path="FolderName"/>
     <developer id="com.github.UserName">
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

- Make sure to complete the pull request template

To publish a new version, open a pull request that changes `commit`. To withdraw a theme, delete its `bundle/<id>/` folder.

## Copying or Reusing

The manifest files and scripts here are licensed under the [GNU General Public License, version 3](LICENSE.md). Each theme keeps its own license, stated in its manifest's `<project_license>`.
