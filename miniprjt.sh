#!/bin/bash
# =============================================
#   MINI PROJET : Backup + Streaming - Ubuntu
# =============================================

BACKUP_SOURCE="/home/$USER/Documents"
BACKUP_DEST="/home/$USER/Backup"

# ── 1. BACKUP ─────────────────────────────────
faire_backup() {
    mkdir -p "$BACKUP_DEST"
    cp -r "$BACKUP_SOURCE"/* "$BACKUP_DEST"/
    echo "✓ Backup terminé : $BACKUP_DEST"
}

# ── 2. TAILLE DU BACKUP ───────────────────────
afficher_taille() {
    if [ ! -d "$BACKUP_DEST" ]; then
        echo "✗ Aucun backup trouvé"
    else
        TAILLE=$(du -sh "$BACKUP_DEST" | cut -f1)
        NOMBRE=$(ls "$BACKUP_DEST" | wc -l)
        echo "✓ Taille du backup   : $TAILLE"
        echo "✓ Nombre de fichiers : $NOMBRE"
    fi
}

# ── 3. LISTER LES FICHIERS ────────────────────
lister_fichiers() {
    if [ ! -d "$BACKUP_DEST" ]; then
        echo "✗ Aucun backup trouvé"
    else
        echo "─────────────────────────────"
        echo "  Fichiers dans le backup :"
        echo "─────────────────────────────"
        ls -lh "$BACKUP_DEST"
        echo "─────────────────────────────"
    fi
}

# ── 4. INFOS VIDÉO ────────────────────────────
infos_video() {
    echo "Entrez le chemin de votre vidéo :"
    read VIDEO
    if [ ! -f "$VIDEO" ]; then
        echo "✗ Fichier introuvable"
        return
    fi
    echo "─────────────────────────────"
    echo "  Infos de la vidéo :"
    echo "─────────────────────────────"
    echo "✓ Nom    : $(basename $VIDEO)"
    echo "✓ Taille : $(du -sh $VIDEO | cut -f1)"
    ffprobe -v quiet -show_entries \
        format=duration,bit_rate \
        -show_entries stream=codec_name,width,height \
        -of default=noprint_wrappers=1 "$VIDEO" 2>/dev/null
    echo "─────────────────────────────"
}

# ── 5. STREAMING ──────────────────────────────
lancer_stream() {
    echo "Entrez le chemin de votre vidéo :"
    read VIDEO
    if [ ! -f "$VIDEO" ]; then
        echo "✗ Fichier introuvable"
        exit 1
    fi
    echo "─────────────────────────────"
    echo "✓ Infos de la vidéo :"
    echo "  Nom    : $(basename $VIDEO)"
    echo "  Taille : $(du -sh $VIDEO | cut -f1)"
    echo "─────────────────────────────"
    echo "✓ Stream lancé → ouvrez VLC et entrez :"
    echo "  http://localhost:8080/stream.m3u8"
    echo "─────────────────────────────"
    ffmpeg -re -i "$VIDEO" -f hls -hls_time 4 /tmp/stream.m3u8 &
    python3 -m http.server 8080 --directory /tmp
}

# ── MENU ──────────────────────────────────────
while true; do
    echo ""
    echo "=============================="
    echo "  1. Faire un backup"
    echo "  2. Afficher la taille du backup"
    echo "  3. Lister les fichiers sauvegardés"
    echo "  4. Afficher les infos d'une vidéo"
    echo "  5. Lancer le streaming"
    echo "  0. Quitter"
    echo "=============================="
    read -p "Votre choix : " CHOIX

    case $CHOIX in
        1) faire_backup ;;
        2) afficher_taille ;;
        3) lister_fichiers ;;
        4) infos_video ;;
        5) lancer_stream ;;
        0) echo "Au revoir !" ; exit 0 ;;
        *) echo "Choix invalide" ;;
    esac
done
