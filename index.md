---
layout: welcome
styles:
    - href: "style/welcome.css"
scripts:
    - src: "build/welcome.js"
      defer: true
---

{% assign welcomeTags = "transport,énergie,numérique,légumes" | split: "," %}

<main id="f-page" class="container">
  <h1>Trouvez une alternative</h1>

  <div class="fl-accueil mb-2">
    <h2>Toutes les pages</h2>
    <ul>
        {%- for wb_page in site.wb_pages -%}
        <li><a href="{{ wb_page.url | relative_url }}">{{ wb_page.nom }}</a></li>
        {%- endfor -%}
    </ul>
  </div>

</main>
