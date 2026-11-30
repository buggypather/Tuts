# Article site (GitHub Pages + Just the Docs)

This folder is a ready-to-publish website. Each article is its own page, grouped in a sidebar menu with collapsible sections and a search box.

## Before you upload

Open `_config.yml` and replace the placeholders:

- `YOUR-SITE-TITLE`: the name shown at the top of every page (also in `index.md`).
- `YOUR-USERNAME`: your GitHub username.
- `YOUR-REPO-NAME`: the repository name you pick below. If you name the repository `YOUR-USERNAME.github.io`, set `baseurl: ""` instead.

## Publish it

1. On GitHub, create a new **public** repository (for example `articles`). Don't add a README there; this folder has one.
2. Upload the files:
   - **In the browser:** open the new repository, choose **Add file > Upload files**, drag in everything inside this folder (keep the `databases`, `android` and `termux-scripts` folders), then **Commit changes**. Note: `.gitignore` is a hidden file; it's optional, so skip it if your file picker hides it.
   - **With git:** in this folder run
     ```
     git init
     git add .
     git commit -m "First version of the site"
     git branch -M main
     git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO-NAME.git
     git push -u origin main
     ```
3. In the repository, open **Settings > Pages**. Under **Build and deployment**, set **Source** to **Deploy from a branch**, pick branch **main** and folder **/ (root)**, then **Save**.
4. Wait a minute or two. The **Actions** tab shows the build; when it's green, **Settings > Pages** shows the address, usually `https://YOUR-USERNAME.github.io/YOUR-REPO-NAME/`.

## Add a new article later

1. Write it as a Markdown file (`.md`) and put it in the folder of its section, for example `databases/`.
2. Add this block at the very top of the file:
   ```
   ---
   title: "Short name for the menu"
   parent: Databases
   nav_order: 4
   ---
   ```
   `parent` must match the section's title exactly (`Databases`, `Android`, `Termux` or `Shizuku`). `nav_order` sets its place in the menu.
3. Upload or push the file. The site rebuilds by itself in a minute or two.

To start a new section, copy one of the section `index.md` files (for example `android/index.md`) into a new folder, change its `title` and `nav_order`, and use that title as `parent` in its articles.

To offer a file for download, put it in the section's `downloads/` folder and link to it, as `termux-scripts/start-shizuku.md` does.

## Preview on your computer (optional)

Install Ruby, then in this folder run `bundle install` and `bundle exec jekyll serve`, and open http://localhost:4000/YOUR-REPO-NAME/.
