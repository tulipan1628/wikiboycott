#!/bin/env bash

set -uo pipefail

NC='\033[0m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
TAG_FILE=all-tags.txt
ALTERNATIVES_FILE=alternatives_to.txt

print_red() {
    echo -e "${RED}$1${NC}"
}
print_yellow() {
    echo -e "${YELLOW}$1${NC}"
}

# Build tags and alternatives lists
for i in _notices/*; do
    yq -f '.' -r <"$i" | yq 'select(.tags != null) | .tags | .[]' -r >>"$TAG_FILE"
    yq -f '.' -r <"$i" | yq 'select(.alternative_a != null) | .alternative_a' -r >>"$ALTERNATIVES_FILE"
done
sort -u "$TAG_FILE" >"${TAG_FILE}".tmp
mv "${TAG_FILE}".tmp "$TAG_FILE"
sort -u "$ALTERNATIVES_FILE" >"${ALTERNATIVES_FILE}".tmp
mv "${ALTERNATIVES_FILE}".tmp "$ALTERNATIVES_FILE"

ABORT=0
NOTICE=0
while IFS= read -r i; do
    notice_name="$(basename "$i" .md | sed -e 's/\.$//')"
    sed -e '0,/^---$/d' -e '/^---$/,$d' "$i" > /tmp/metadata.yml
    # Removed files can appears here, don’t check them
    if [[ -e $i ]]; then
        if [[ $i == "Adobe Photoshop.md" ]]; then
            msg="⛔ Encore une notice sur Photoshop 😒"
            print_red "$msg"
            glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
            ABORT=1
        fi
        if grep -q "^$notice_name$" "$TAG_FILE"; then
            msg="⚠️ La notice $i porte le nom d’un tag ! Cela peut indiquer une notice inutile."
            print_yellow "$msg"
            glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
            NOTICE=1
        fi
        if grep -q "^$notice_name$" "$ALTERNATIVES_FILE"; then
            msg="⛔ La notice $i porte le nom d’une alternative ! Cela indique très certainement une notice inutile."
            print_red "$msg"
            glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
            ABORT=1
        fi
        if [[ -z "$(yq 'select(. != null)' </tmp/metadata.yml)" ]]; then
            msg="⛔ Les métadonnées de la notice $i sont vides ! "
            print_red "$msg"
            glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
            ABORT=1
        elif [[ -z "$(sed '/^---$/,/^---$/{/^---$/!{/^---$/!d}}' "$i" | sed -e "/^---$\|^$/d")" ]]; then
            msg="⛔ La notice $i est vide ! (la 2ème partie de la notice, en markdown, est vide.)"
            print_red "$msg"
            glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
            ABORT=1
        else
            if [[ -z "$(yq 'select(.site_web != null)' </tmp/metadata.yml)" ]] || [[ -z "$(yq 'select(.site_web != "")' </tmp/metadata.yml)" ]]; then
                msg="⛔ Les métadonnées de la notice $i ne contiennent pas l’URL du projet ! "
                print_red "$msg"
                glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
                ABORT=1
            fi
            if [[ -z "$(yq 'select(.description_courte != null)' </tmp/metadata.yml)" ]] || [[ -z "$(yq 'select(.description_courte != "")' </tmp/metadata.yml)" ]]; then
                msg="⛔ Les métadonnées de la notice $i ne contiennent pas de description courte ! "
                print_red "$msg"
                glab mr note create "$CI_MERGE_REQUEST_IID" -m "$msg"
                ABORT=1
            fi
        fi
    fi
done < <(git diff --name-only HEAD HEAD~1 | grep "_notices/.*md")

if [[ $ABORT -eq 1 ]]; then
    glab mr note create "$CI_MERGE_REQUEST_IID" -m "⛔ La notice $i a un ou plusieurs red flags qui justifient une fermeture automatique de la merge request. Ne pas hésiter à la rouvrir si c’est une erreur."
    glab mr close "$CI_MERGE_REQUEST_IID"
elif [[ $NOTICE -eq 0 ]]; then
    glab mr approve "$CI_MERGE_REQUEST_IID"
    glab mr note create "$CI_MERGE_REQUEST_IID" -m "✅ Le robot de vérification est passé et n’a rien noté de gênant."
fi
