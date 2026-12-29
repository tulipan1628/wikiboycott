---
sitemap: false
layout: default
styles:
    - href: "style/tag-une-notice.css"
---

{% assign allTags =  site.wb_pages | map: 'tags' | uniq | sort_natural %}

# Page avec les tags qui n'ont qu'une seule page

Voici les tags pour lesquelles il n'y a qu'une seule page


{%- for tag in allTags -%}

    {%- comment -%}
        Du "capture" au "assign pageCount", l'objectif est de trouver le nombre de posts avec
        un certain tag
        Je n'ai pas trouvé mieux en liquid que de générer une chaine de caractère dans un "capture"
        avec un for et un if puis de mesurer la taille de la chaine générée
    {%- endcomment -%}

    {%- capture counter -%}
        {%- for wb_page in site.wb_pages -%}
            {%- if wb_page.tags contains tag -%}x{%- endif -%}
        {%- endfor -%}
    {%- endcapture -%}

    {%- assign pageCount = counter | strip | remove: " " | size -%}


    {%- if pageCount == 1 -%}

## {{ tag }} ({{ pageCount }})
        {%- for wb_page in site.wb_pages -%}
            {%- if wb_page.tags contains tag -%}
        * <a href="{{ wb_page.url | relative_url }}">{{ wb_page.nom }}</a>
            {%- endif -%}
        {%- endfor -%}

    {%- endif -%}

{%- endfor -%}

<style>
    details{
        margin-bottom: 1rem;
    }

    summary > * {
        display: inline;
    }
</style>