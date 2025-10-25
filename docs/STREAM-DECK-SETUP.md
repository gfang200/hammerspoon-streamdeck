# Stream Deck Profile Setup

## Important: Make Sure You're on the "Lua Server" Profile!

### How to Switch Profiles in Stream Deck:

1. **Open the Stream Deck software** on your Mac
2. Look at the **top left** of the Stream Deck software window
3. You should see a **profile dropdown menu**
4. Click it and select **"Lua Server"**

### Your Button Layout on "Lua Server" Profile:

```
Row 0 (Top):
[Chrome] [Finder] [Windows] [Move] [empty]
          ↑         ↑         ↑       ↑
        Button 1  Button 2  Button 3  Button 4 (NEW!)
```

## Troubleshooting

### Can't See the "Move" Button?

**Check these:**

1. ✅ **Are you on the "Lua Server" profile?**
   - Look at profile dropdown in Stream Deck software
   - Should say "Lua Server" (not "Default Profile")

2. ✅ **Did Stream Deck restart?**
   - Quit Stream Deck completely (Cmd+Q)
   - Reopen it from Applications

3. ✅ **Check button configuration:**
   ```bash
   cd /Users/georgefang/code/hammerspoon
   ./bin/stream-deck/stream-deck-get.sh
   ```
   You should see:
   ```
   [0,3] Open
       Title: Move
       URL: /Users/georgefang/code/hammerspoon/bin/actions/open-move-window.sh
       Type: open
   ```

### Still Not Showing?

The button is at position **[0,3]** which means:
- **Row 0** (top row)
- **Column 3** (4th button from left, counting from 0)

On your 5-column × 3-row Stream Deck:
```
Position [0,3] is HERE ↓
[0] [1] [2] [3] [4]
[5] [6] [7] [8] [9]
...
```

## Profile Configuration

**Always add buttons to "Lua Server" profile:**
- Profile UUID: `2EB4D3AC-B30B-4172-9B9A-43A7AEF1E751`
- Profile Path: `~/Library/Application Support/com.elgato.StreamDeck/ProfilesV2/2EB4D3AC-B30B-4172-9B9A-43A7AEF1E751.sdProfile/`
- Main Page: `Profiles/AFM1Q61NQ942J6CF4K7KVC58G8Z/`

