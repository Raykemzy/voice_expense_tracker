# Voice Expense Tracker

A minimalist, voice-first expense tracking application built with Flutter. It allows users to log expenses naturally using their voice, which is then processed into structured data using AI.

## 🚀 Features
- **Voice-to-Log**: Just speak your expense (e.g., "Spent 50 dollars on groceries today") and let the AI handle the rest.
- **Offline-First**: All data is stored locally using Hive, ensuring the app works without an internet connection.
- **AI Processing**: Uses Supabase Edge Functions with Whisper for transcription and a language model for parsing structured expense data.
- **Modern UI**: A sleek, minimalist design with smooth animations and interactive elements.
- **Data Export**: Export your expenses to PDF or CSV for easy tracking.

## 🛠 Tech Stack
- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Local Database**: [Hive](https://docs.hivedb.dev/)
- **Backend Services**: [Supabase](https://supabase.com) (Auth, Edge Functions)
- **Audio Recording**: `record` package
- **Styling**: Google Fonts (Inter/Outfit)

## 📂 Project Structure
- `lib/core`: Application constants, theme, and utility functions.
- `lib/data`: Data sources (local/remote) and repository implementations.
- `lib/domain`: Domain models and business logic services.
- `lib/presentation`: UI components, screens, and state providers.
- `supabase/functions`: Edge functions for server-side AI processing.

## 🏁 Getting Started

### Prerequisites
- Flutter SDK (^3.10.7)
- Supabase account with Edge Functions enabled
- OpenAI API Key (configured in Supabase)

### Setup
1. **Clone the repository**:
   ```bash
   git clone https://github.com/Raykemzy/voice_expense_tracker.git
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Setup environment variables**:
   Create a `.env` file in the root directory and add your Supabase credentials:
   ```env
   SUPABASE_URL=your_supabase_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   ```
4. **Deploy Supabase Edge Functions**:
   ```bash
   supabase functions deploy process-expense
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```

## 📄 License
MIT
