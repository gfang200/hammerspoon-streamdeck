# Architecture: Adding AI Features to Hammerspoon Stream Deck

## Recommended: Dual Service Architecture

### Services

1. **Hammerspoon Server (Lua)** - Port 8080
   - Fast, simple Mac automation
   - Window management, app launching
   - Direct macOS API access
   
2. **Express Server (TypeScript)** - Port 3000
   - AI/ML features (image generation, ChatGPT, etc.)
   - Complex async workflows
   - External API integrations
   - Database operations (if needed)

### Button Routing

Simple buttons → Hammerspoon
Complex/AI buttons → Express

```typescript
// Stream Deck button configs:

// Simple: Direct to Hammerspoon
{ url: "http://localhost:8080/chrome" }

// AI: Goes to Express
{ url: "http://localhost:3000/generate-image" }
```

## Why This Works Best

### 1. Right Tool for the Job
- **Hammerspoon**: macOS automation (what it's built for)
- **Express**: AI/API orchestration (what Node.js excels at)

### 2. Independent Scaling
- Hammerspoon stays fast and simple
- Express can handle long-running AI tasks without blocking

### 3. Cross-Service Communication (Optional)
Express can call Hammerspoon when needed:

```typescript
// Express calls Hammerspoon after AI completes
async function generateAndDisplay(prompt: string) {
  // Generate image with AI
  const imageUrl = await openai.images.generate({ prompt });
  
  // Download image
  await downloadImage(imageUrl, '/tmp/generated.png');
  
  // Tell Hammerspoon to display it
  await fetch('http://localhost:8080/show-image', {
    method: 'POST',
    body: JSON.stringify({ path: '/tmp/generated.png' })
  });
}
```

## Example: Express AI Service

```typescript
// server.ts
import express from 'express';
import OpenAI from 'openai';

const app = express();
const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

// AI image generation
app.post('/generate-image', async (req, res) => {
  try {
    const { prompt } = req.body;
    
    // Generate image (async/await - much cleaner than Lua callbacks!)
    const response = await openai.images.generate({
      model: "dall-e-3",
      prompt: prompt,
      n: 1,
      size: "1024x1024",
    });
    
    const imageUrl = response.data[0].url;
    
    // Download and save
    const imagePath = await downloadImage(imageUrl, '/tmp/ai-image.png');
    
    // Tell Hammerspoon to display it
    await fetch('http://localhost:8080/display-image', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ path: imagePath })
    });
    
    res.json({ success: true, imageUrl, imagePath });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.listen(3000, () => console.log('AI service on :3000'));
```

```lua
-- In Hammerspoon server.lua
["/display-image"] = function()
  local body = hs.http.jsonDecode(request.body)
  local imagePath = body.path
  
  -- Open image in Preview
  os.execute("open " .. imagePath)
  
  -- Or use Hammerspoon to position the Preview window
  hs.timer.doAfter(1, function()
    local preview = hs.application.get("Preview")
    if preview then
      local win = preview:mainWindow()
      win:setFrame({ x = 100, y = 100, w = 1024, h = 1024 })
    end
  end)
  
  return "OK", 200, {}
end
```

## Deployment

```bash
# Terminal 1: Hammerspoon (already running)
# Just keep Hammerspoon running normally

# Terminal 2: Express AI Service
cd ~/code/hammerspoon-ai-service
npm start
```

Or use a process manager:
```bash
# Install PM2
npm install -g pm2

# Start Express service
pm2 start server.ts --name ai-service

# Auto-start on boot
pm2 startup
pm2 save
```

## When to Use What

### Use Hammerspoon (Lua) for:
✅ Opening/closing apps
✅ Window positioning
✅ Keyboard shortcuts
✅ System alerts
✅ File operations
✅ Anything that needs direct macOS API access

### Use Express (TypeScript) for:
✅ AI/ML (OpenAI, Stability AI, etc.)
✅ Long-running tasks
✅ Complex API orchestration
✅ Database operations
✅ Authentication/sessions
✅ Webhooks
✅ Anything that benefits from npm ecosystem

## Summary

**For AI features, create a separate Express service**. Keep Hammerspoon for what it's great at (Mac automation), and let Express handle the heavy AI lifting with proper async/await, TypeScript safety, and the full npm ecosystem.

This gives you:
- ✅ Best performance for each use case
- ✅ Clean separation of concerns
- ✅ Easy to test and maintain
- ✅ Can scale independently
- ✅ Right tool for each job

