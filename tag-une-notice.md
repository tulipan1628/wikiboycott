---
sitemap: false
layout: default
styles:
    - href: "style/tag-une-notice.css"
---

{% assign allTags =  site.notices | map: 'tags' | uniq | sort_natural %}

# Page avec les tags qui n'ont qu'une seule notice

Voici les tags pour lesquelles il n'y a qu'une seule notice


{%- for tag in allTags -%}

    {%- comment -%}
        Du "capture" au "assign noticeCount", l'objectif est de trouver le nombre de posts avec
        un certain tag
        Je n'ai pas trouvé mieux en liquid que de générer une chaine de caractère dans un "capture"
        avec un for et un if puis de mesurer la taille de la chaine générée
    {%- endcomment -%}

    {%- capture counter -%}
        {%- for notice in site.notices -%}
            {%- if notice.tags contains tag -%}x{%- endif -%}
        {%- endfor -%}
    {%- endcapture -%}

    {%- assign noticeCount = counter | strip | remove: " " | size -%}


    {%- if noticeCount == 1 -%}

## {{ tag }} ({{ noticeCount }})
        {%- for notice in site.notices -%}
            {%- if notice.tags contains tag -%}
        * <a href="{{ notice.url | relative_url }}">{{ notice.nom }}</a>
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