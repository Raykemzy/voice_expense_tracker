/// <reference lib="deno.ns" />
import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const openaiApiKey = Deno.env.get('OPENAI_API_KEY');
    if (!openaiApiKey) {
      throw new Error("Missing OPENAI_API_KEY secret");
    }

    let textToParse = "";

    const contentType = req.headers.get('content-type') || '';
    if (contentType.includes('multipart/form-data')) {
      const formData = await req.formData();
      const file = formData.get('file');

      if (!file || !(file instanceof File)) {
        throw new Error("Missing audio file in form data");
      }

      const whisperFormData = new FormData();
      whisperFormData.append('file', file);
      whisperFormData.append('model', 'whisper-1');

      const transcribeRes = await fetch('https://api.openai.com/v1/audio/transcriptions', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${openaiApiKey}`
        },
        body: whisperFormData
      });

      if (!transcribeRes.ok) {
        const errorText = await transcribeRes.text();
        console.error("Whisper Error:", errorText);
        throw new Error(`Transcription failed: ${transcribeRes.statusText}`);
      }

      const transcribeResult = await transcribeRes.json();
      textToParse = transcribeResult.text;
      console.log(`Transcribed text: "${textToParse}"`);
      
      if (!textToParse || textToParse.trim() === '') {
        throw new Error("No speech detected in the audio.");
      }
    } else if (contentType.includes('application/json')) {
      const body = await req.json();
      if (!body.text) {
        throw new Error("Missing 'text' inside JSON body");
      }
      textToParse = body.text;
      console.log(`Received text: "${textToParse}"`);
    } else {
      throw new Error("Unsupported content type. Must be multipart/form-data or application/json");
    }

    // 3. Parse expense details using LLM
    const categories = [
      "Food & Dining", 
      "Transportation", 
      "Shopping", 
      "Entertainment", 
      "Health & Wellness", 
      "Housing & Utilities", 
      "Personal Care", 
      "Education", 
      "Gift & Donation", 
      "Others"
    ];

    const systemPrompt = `
      You are an expense parsing assistant for a mobile app.
      The user will provide a transcribed voice message or a typed text representing an expense.
      Extract the amount, category, and note.
      
      RULES:
      1. Use EXCLUSIVELY one of these categories: ${categories.join(', ')}.
      2. If you are unsure, use "Others".
      3. For "amount", return the raw number.
      4. For "currency", if not specified, default to "NGN".
      
      Return EXCLUSIVELY a JSON object with the following schema:
      {
        "amount": number,
        "currency": string,
        "category": string,
        "note": string, // Max 4 words summary.
        "is_planned": boolean
      }
      Do not include markdown blocks, just the JSON.
    `;

    const chatRes = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${openaiApiKey}`
      },
      body: JSON.stringify({
        model: 'gpt-4o-mini',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: textToParse }
        ],
        temperature: 0.1 
      })
    });

    if (!chatRes.ok) {
      const errorText = await chatRes.text();
      console.error("GPT Error:", errorText);
      throw new Error("Failed to parse expense using LLM");
    }

    const chatResult = await chatRes.json();
    const parsedRaw = chatResult.choices[0].message.content.trim();
    
    const cleanedRaw = parsedRaw.replace(/^```json\n?/, '').replace(/\n?```$/, '');
    const finalData = JSON.parse(cleanedRaw);

    return new Response(JSON.stringify({
      success: true,
      originalText: textToParse,
      expense: finalData
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });

  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : "Unknown error occurred";
    return new Response(JSON.stringify({ success: false, error: errorMsg }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400
    });
  }
});
