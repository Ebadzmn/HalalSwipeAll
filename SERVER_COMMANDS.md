# HalalSwipe চালানোর সহজ নিয়ম

> **মনে রাখবেন:** Cloudflare Tunnel আপনার ম্যাকে **অটোমেটিক চালু থাকে** — ওটার জন্য আপনার প্রতিদিন কিছুই করতে হবে না। শুধু নিচের ২টা কমান্ড ২টা আলাদা টার্মিনালে চালালেই দুটি লাইভ লিংক কাজ করবে!

---

## ১. Backend চালু করতে (`https://api.ebadzmn.live`)

**১ম Terminal খুলে এই ১ লাইন কপি করে এন্টার দিন:**
```bash
cd /Users/entropy/HalalSwipeAll/halalswipe_backend && npm run dev
```
- **বন্ধ করতে:** কিবোর্ডে `Ctrl + C` চাপুন।

---

## ২. Admin Dashboard চালু করতে (`https://halalswipe.ebadzmn.live`)

**নতুন আরেকটি (২য়) Terminal খুলে এই ১ লাইন কপি করে এন্টার দিন:**
```bash
cd /Users/entropy/HalalSwipeAll/halalswipeadmin && npm run dev
```
- **বন্ধ করতে:** কিবোর্ডে `Ctrl + C` চাপুন।

---

## ৩. কখনো যদি Cloudflare Tunnel বন্ধ বা চালু করতে চান (ঐচ্ছিক)

*(স্বাভাবিক সময়ে এগুলো কখনোই লাগবে না, শুধু পুরো টানেল বন্ধ রাখতে চাইলে ব্যবহার করবেন)*

- **Tunnel বন্ধ করতে:**
  ```bash
  launchctl bootout gui/505 ~/Library/LaunchAgents/com.cloudflare.halalswipe-backend.plist
  ```
- **Tunnel আবার চালু করতে:**
  ```bash
  launchctl bootstrap gui/505 ~/Library/LaunchAgents/com.cloudflare.halalswipe-backend.plist
  ```
