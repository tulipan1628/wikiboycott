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

  <div class="fl-accueil row mb-2">
    <h2>Toutes les pages</h2>
    <ul>
        {%- for notice in site.notices -%}
        <li><a href="{{ notice.url | relative_url }}">{{ notice.nom }}</a></li>
        {%- endfor -%}
    </ul>
  </div>

</main>
