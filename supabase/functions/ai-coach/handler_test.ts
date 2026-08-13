import {
  assertEquals,
  assertThrows,
} from "jsr:@std/assert@1.0.18";
import {
  buildGeminiRequest,
  parseGeminiResponse,
  parsePayload,
} from "./handler.ts";

Deno.test("payload context ve geçmişi Gemini isteğine taşır", () => {
  const payload = parsePayload({
    question: "Bugün kaç kalorim kaldı?",
    context: { nutrition: { calories: { remaining: 400 } } },
    history: [{ role: "user", message: "Merhaba" }],
  });
  const request = buildGeminiRequest(payload, "system");
  assertEquals((request.contents as unknown[]).length, 2);
  assertEquals(JSON.stringify(request).includes("remaining"), true);
});

Deno.test("empty context kabul edilir ve sahte veri eklenmez", () => {
  const payload = parsePayload({ question: "Durumum ne?", context: {} });
  const request = buildGeminiRequest(payload, "system");
  assertEquals(JSON.stringify(request).includes("FITTRACK_CONTEXT:\\n{}"), true);
});

Deno.test("hassas veya başka kullanıcı kimliği içeren context reddedilir", () => {
  for (const field of ["user_id", "email", "access_token", "api_key"]) {
    assertThrows(() => parsePayload({
      question: "Test",
      context: { [field]: "sensitive-value" },
    }));
  }
});

Deno.test("Gemini JSON cevabı kontrollü modele çevrilir", () => {
  const response = parseGeminiResponse({
    candidates: [{
      content: {
        parts: [{
          text: JSON.stringify({
            answer: "400 kcal kaldı.",
            suggestions: ["Öğün öner"],
            response_type: "nutrition_recommendation",
            metadata: {
              food_ids: ["food-1", "invented-food"],
              confidence: "high",
              data_source: "fittrack_food_catalog",
            },
          }),
        }],
      },
    }],
  }, {
    nutrition_recommendations: {
      candidates: [{ food_id: "food-1", name: "Yoğurt" }],
    },
  });
  assertEquals(response.answer, "400 kcal kaldı.");
  assertEquals(response.response_type, "nutrition_recommendation");
  assertEquals(response.metadata?.food_ids, ["food-1"]);
  assertEquals(response.metadata?.confidence, "high");
});

Deno.test("metadata context dışında exercise ve food id kabul etmez", () => {
  const response = parseGeminiResponse({
    candidates: [{
      content: {
        parts: [{
          text: JSON.stringify({
            answer: "Öneri hazır.",
            suggestions: [],
            response_type: "progressive_overload",
            metadata: {
              exercise_id: "invented-exercise",
              food_ids: ["invented-food"],
              data_source: "fittrack_context",
            },
          }),
        }],
      },
    }],
  });
  assertEquals(response.metadata?.exercise_id, undefined);
  assertEquals(response.metadata?.food_ids, []);
});

Deno.test("boş Gemini cevabı reddedilir", () => {
  assertThrows(() => parseGeminiResponse({ candidates: [] }));
});
