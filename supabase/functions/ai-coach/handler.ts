export type CoachPayload = {
  question: string;
  context: Record<string, unknown>;
  history: Array<{ role: "user" | "assistant"; message: string }>;
};

export type CoachResponse = {
  answer: string;
  suggestions: string[];
  response_type?: string;
  metadata?: Record<string, unknown>;
};

const forbiddenKeys = [
  "access_token",
  "api_key",
  "apikey",
  "email",
  "password",
  "refresh_token",
  "secret",
  "service_role",
  "token",
  "user_id",
];

const allowedResponseTypes = new Set([
  "general",
  "nutrition",
  "workout",
  "progress",
  "progressive_overload",
  "nutrition_recommendation",
  "meal_recommendation",
]);

export function parsePayload(value: unknown): CoachPayload {
  if (!isRecord(value)) throw new Error("invalid_payload");
  const allowedKeys = new Set(["question", "context", "history"]);
  if (Object.keys(value).some((key) => !allowedKeys.has(key))) {
    throw new Error("unexpected_field");
  }

  const question = value.question;
  if (typeof question !== "string" || question.trim().length === 0) {
    throw new Error("question_required");
  }
  if (question.trim().length > 1_000) throw new Error("question_too_long");
  if (!isRecord(value.context)) throw new Error("context_required");
  if (containsForbiddenKey(value.context)) {
    throw new Error("sensitive_context_rejected");
  }
  if (JSON.stringify(value.context).length > 100_000) {
    throw new Error("context_too_large");
  }

  const rawHistory = value.history ?? [];
  if (!Array.isArray(rawHistory) || rawHistory.length > 8) {
    throw new Error("invalid_history");
  }
  const history: CoachPayload["history"] = rawHistory.map((turn) => {
    if (!isRecord(turn)) throw new Error("invalid_history");
    const role = turn.role;
    const message = turn.message;
    if (
      (role !== "user" && role !== "assistant") ||
      typeof message !== "string" ||
      message.trim().length === 0 ||
      message.length > 2_000
    ) {
      throw new Error("invalid_history");
    }
    return { role, message: message.trim() };
  });

  return {
    question: question.trim(),
    context: value.context,
    history,
  };
}

export function buildGeminiRequest(
  payload: CoachPayload,
  systemInstruction: string,
): Record<string, unknown> {
  return {
    systemInstruction: { parts: [{ text: systemInstruction }] },
    contents: [
      ...payload.history.map((turn) => ({
        role: turn.role === "assistant" ? "model" : "user",
        parts: [{ text: turn.message }],
      })),
      {
        role: "user",
        parts: [
          {
            text: `${payload.question}\n\nFITTRACK_CONTEXT:\n${JSON.stringify(payload.context)}`,
          },
        ],
      },
    ],
    generationConfig: {
      temperature: 0.35,
      maxOutputTokens: 1_600,
      responseMimeType: "application/json",
      responseJsonSchema: {
        type: "object",
        additionalProperties: false,
        required: ["answer", "suggestions", "response_type", "metadata"],
        properties: {
          answer: { type: "string" },
          suggestions: {
            type: "array",
            maxItems: 3,
            items: { type: "string" },
          },
          response_type: {
            type: "string",
            enum: [
              "general",
              "nutrition",
              "workout",
              "progress",
              "progressive_overload",
              "nutrition_recommendation",
              "meal_recommendation",
            ],
          },
          metadata: {
            type: "object",
            additionalProperties: false,
            properties: {
              exercise_id: { type: "string" },
              food_ids: { type: "array", items: { type: "string" } },
              confidence: {
                type: "string",
                enum: ["low", "medium", "high"],
              },
              data_source: {
                type: "string",
                enum: ["fittrack_context", "fittrack_food_catalog"],
              },
            },
          },
        },
      },
    },
    store: false,
  };
}

export function parseGeminiResponse(
  value: unknown,
  context: Record<string, unknown> = {},
): CoachResponse {
  if (!isRecord(value)) throw new Error("invalid_gemini_response");
  const candidates = value.candidates;
  if (!Array.isArray(candidates) || candidates.length === 0) {
    throw new Error("empty_gemini_response");
  }
  const candidate = candidates[0];
  if (!isRecord(candidate) || !isRecord(candidate.content)) {
    throw new Error("invalid_gemini_response");
  }
  const parts = candidate.content.parts;
  if (!Array.isArray(parts)) throw new Error("invalid_gemini_response");
  const text = parts
    .filter(isRecord)
    .map((part) => part.text)
    .filter((part): part is string => typeof part === "string")
    .join("")
    .trim();
  if (!text) throw new Error("empty_gemini_response");

  const parsed: unknown = JSON.parse(text);
  if (!isRecord(parsed) || typeof parsed.answer !== "string") {
    throw new Error("invalid_coach_response");
  }
  const answer = parsed.answer.trim();
  if (!answer) throw new Error("empty_coach_response");
  const suggestions = Array.isArray(parsed.suggestions)
    ? parsed.suggestions
      .filter((item): item is string => typeof item === "string")
      .map((item) => item.trim())
      .filter(Boolean)
      .slice(0, 3)
    : [];
  const responseType = typeof parsed.response_type === "string" &&
      allowedResponseTypes.has(parsed.response_type)
    ? parsed.response_type
    : undefined;
  const metadata = sanitizeMetadata(parsed.metadata, context);

  return { answer, suggestions, response_type: responseType, metadata };
}

function sanitizeMetadata(
  value: unknown,
  context: Record<string, unknown>,
): Record<string, unknown> | undefined {
  if (!isRecord(value) || containsForbiddenKey(value)) return undefined;
  const metadata: Record<string, unknown> = {};
  const allowedExerciseIds = collectIds(context.exercise_performance, "exercise_id");
  const allowedFoodIds = collectIds(context.nutrition_recommendations, "food_id");
  if (
    typeof value.exercise_id === "string" &&
    allowedExerciseIds.has(value.exercise_id)
  ) metadata.exercise_id = value.exercise_id;
  if (Array.isArray(value.food_ids)) {
    metadata.food_ids = value.food_ids
      .filter((item): item is string => typeof item === "string")
      .filter((item) => allowedFoodIds.has(item))
      .slice(0, 10);
  }
  if (["low", "medium", "high"].includes(String(value.confidence))) {
    metadata.confidence = value.confidence;
  }
  if (["fittrack_context", "fittrack_food_catalog"].includes(String(value.data_source))) {
    metadata.data_source = value.data_source;
  }
  return metadata;
}

function collectIds(value: unknown, key: string): Set<string> {
  const ids = new Set<string>();
  const visit = (child: unknown) => {
    if (Array.isArray(child)) {
      child.forEach(visit);
      return;
    }
    if (!isRecord(child)) return;
    for (const [childKey, nested] of Object.entries(child)) {
      if (childKey === key && typeof nested === "string") ids.add(nested);
      visit(nested);
    }
  };
  visit(value);
  return ids;
}

export function containsForbiddenKey(value: unknown): boolean {
  if (Array.isArray(value)) return value.some(containsForbiddenKey);
  if (!isRecord(value)) return false;
  return Object.entries(value).some(([key, child]) => {
    const normalized = key.toLowerCase();
    return forbiddenKeys.some((forbidden) => normalized.includes(forbidden)) ||
      containsForbiddenKey(child);
  });
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}
