#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-index}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="$HOME/Desktop/AppleMail_Backup_$TIMESTAMP"
MAIL_DIR="$HOME/Library/Mail"
SAVED_STATE="$HOME/Library/Saved Application State/com.apple.mail.savedState"

echo "1. Quitting Apple Mail..."
osascript -e 'quit app "Mail"' 2>/dev/null || true
sleep 2
killall -9 Mail 2>/dev/null || true

mkdir -p "$BACKUP_DIR"

if [ -d "$SAVED_STATE" ]; then
  echo "2. Clearing crashed window state..."
  mv "$SAVED_STATE" "$BACKUP_DIR/"
fi

if [ "$MODE" = "--full-reset" ]; then
  echo "3. Full Reset: Moving entire ~/Library/Mail to $BACKUP_DIR..."
  if [ -d "$MAIL_DIR" ]; then
    mv "$MAIL_DIR" "$BACKUP_DIR/Mail"
    echo "   Moved ~/Library/Mail to backup."
  else
    echo "   ~/Library/Mail not found."
  fi
else
  echo "3. Index Rebuild: Moving Envelope Index files to $BACKUP_DIR..."
  FOUND=0
  while IFS= read -r -d '' file; do
    mv "$file" "$BACKUP_DIR/"
    echo "   Backed up and removed: $(basename "$file")"
    FOUND=1
  done < <(find "$MAIL_DIR" -maxdepth 3 -name "Envelope Index*" -print0 2>/dev/null)

  if [ "$FOUND" -eq 0 ]; then
    echo "   No Envelope Index files found (or Full Disk Access needed for Terminal)."
  fi
fi

echo ""
echo "Done! Backup saved at: $BACKUP_DIR"
echo "You can now open Apple Mail."

