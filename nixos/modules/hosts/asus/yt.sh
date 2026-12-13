usage() {
  echo "Usage: yt {video|music} 'YouTube URL'" >&2
  exit 2
}

[[ $# == 2 ]] || usage
case "$1" in
  video)
    library=personal-videos
    options=(-S 'res:1080,ext:mp4:m4a')
    ;;
  music)
    library=music
    options=(-x --audio-format m4a --embed-thumbnail)
    ;;
  *) usage ;;
esac

umask 027
exec yt-dlp --ignore-config --no-playlist --playlist-items 1 --no-overwrites --embed-metadata \
  -P "/srv/media/$library/YouTube" \
  -o '%(title).160B [%(id)s].%(ext)s' \
  "${options[@]}" -- "$2"
