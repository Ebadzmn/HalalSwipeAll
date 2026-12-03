loudflare Tunnel চালানোর জন্য নরমাল সময়ে আপনার কিছুই করতে হবে না — কারণ আপনার ম্যাক অন করলেই এটি নিজে নিজে অটোমেটিক চালু হয়ে যায় (এই মুহূর্তেও চালু আছে)।
তবে আপনি যদি কখনো নিজে bootout কমান্ড দিয়ে টানেল বন্ধ করে থাকেন, তাহলে আবার চালু করতে যেকোনো Terminal খুলে শুধু এই ১ লাইন কমান্ড দেবেন:
bash

launchctl bootstrap gui/505 ~/Library/LaunchAgents/com.cloudflare.halalswipe-backend.plist
(এই এক কমান্ডেই আপনার Backend এবং Admin Dashboard — দুটোর টানেলই একসাথে চালু হয়ে যাবে!)
আর টানেল ঠিকমতো চালু আছে কি না দেখতে চাইলে এই কমান্ডটি দিতে পারেন:
bash

cloudflared tunnel info halalswipe-backend


off korte caile ki korbo
পুরো Cloudflare Tunnel অফ করতে চাইলে যেকোনো Terminal খুলে শুধু এই ১ লাইন কমান্ড দিন:
bash

launchctl bootout gui/505 ~/Library/LaunchAgents/com.cloudflare.halalswipe-backend.plist
(এটি দিলে সাথে সাথে api.ebadzmn.live এবং halalswipe.ebadzmn.live — দুটোর টানেলই বন্ধ হয়ে যাবে।)
আর যদি শুধু একটা সাইট অফ রেখে অন্যটা চালু রাখতে চান: তাহলে টানেল অফ করার দরকার নেই — যেই সাইটটা বন্ধ করতে চান (Backend বা Admin), তার টার্মিনালে গিয়ে শুধু কিবোর্ডে Ctrl + C চাপলেই শুধু ওইটা অফ হয়ে যাবে, অন্যটা চালু থাকবে।
