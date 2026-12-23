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
  <h1>
    <span class="fl-animated-title">
      <span class="fl-animated-title__fixed-item">Trouvez</span>
      <span class="fl-animated-title__fixed-item">une alternative</span>
    </span>
  </h1>

  <div class="fl-accueil row mb-2">
    <div class="col-lg-8">
      <h2 class="text-center">Via les étiquettes…</h2>

      <ul class="fl-tags">
        {% for tag in welcomeTags -%}
          <li class="fl-tags__items">{%- include tag-link.html tag=tag -%}</li>
        {%- endfor -%}
      </ul>
      <!-- Pour changer la liste d'étiquettes, ça se passe tout en haut de la page -->

      <h2 class="text-center">Ou plutôt la recherche !</h2>

      <section
        class="mx-auto my-0 rounded fb-g2 py-3 px-2 col-sm-8 col-lg-8 col-10"
      >
        <div class="row mx-0">
          <div class="px-1 col-10">
            <input
              id="services-search"
              type="search"
              placeholder="Rechercher"
              class="fl-search form-control"
            />
          </div>
          <label class="fc-g7 pt-1 pl-2 col-2" for="services-search">
            <i class="fl-magnifying-icon fas fa-lg"></i>
            <span class="sr-only">Rechercher</span>
          </label>
        </div>
      </section>
    </div>
    <div class="col-lg-4">
      <img src="{{'images/gnu-tux.png' | relative_url}}" alt="">
    </div>
  </div>

  <output></output>

  <!--
    Et genre aussi y'a
     - [une page avec tous les mots-clefs](./all-tags)
     - [une page avec tous les mots-clefs pour lesquels il n'y a qu'une seule page](./tag-une-notice)
  -->
</main>
