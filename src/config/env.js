import dotenv from "dotenv";
import { z } from "zod";

dotenv.config();

const envSchema = z
  .object({
    NODE_ENV: z
      .enum(["development", "staging", "production", "test"])
      .default("development"),

    PORT: z.coerce.number().int().positive().default(4000),

    DATABASE_URL: z
      .string({ required_error: "DATABASE_URL is required" })
      .url("DATABASE_URL must be a valid connection string"),

    JWT_ACCESS_SECRET: z
      .string({ required_error: "JWT_ACCESS_SECRET is required" })
      .min(32, "JWT_ACCESS_SECRET must be at least 32 characters"),

    JWT_REFRESH_SECRET: z
      .string({ required_error: "JWT_REFRESH_SECRET is required" })
      .min(32, "JWT_REFRESH_SECRET must be at least 32 characters"),

    // Used to sign short-lived (~10 min) password-reset tokens issued by
    // /auth/password/verify-otp. Separate from access/refresh secrets so a
    // leaked reset token can never be used as an access token.
    JWT_RESET_SECRET: z
      .string({ required_error: "JWT_RESET_SECRET is required" })
      .min(32, "JWT_RESET_SECRET must be at least 32 characters"),

    JWT_ACCESS_EXPIRES_IN: z.string().default("15m"),
    JWT_REFRESH_EXPIRES_IN: z.string().default("7d"),

    BCRYPT_SALT_ROUNDS: z.coerce
      .number()
      .int()
      .min(10, "BCRYPT_SALT_ROUNDS must be at least 10 for security")
      .max(15, "BCRYPT_SALT_ROUNDS above 15 is too slow for production")
      .default(12),

    CORS_ORIGIN: z.string().default("*"),

    PAYMENTS_MODE: z.enum(["TEST", "LIVE"]).default("TEST"),
    RAZORPAY_KEY_ID: z.union([z.string().min(1), z.literal('')]).optional().transform((value) => value || undefined),
    RAZORPAY_KEY_SECRET: z.union([z.string().min(1), z.literal('')]).optional().transform((value) => value || undefined),
    RAZORPAY_WEBHOOK_SECRET: z.union([z.string().min(1), z.literal('')]).optional().transform((value) => value || undefined),
    SIGNUP_WALLET_BONUS: z.coerce.number().int().min(0).max(100000).default(100),

    // ---- Frontend URL ----
    // Base URL of the public Epic Wedplanner frontend. Used inside transactional emails
    // to build "Login Now" / "Resubmit" buttons that link the user back into
    // the app. Override per environment via .env:
    //   FRONTEND_URL=https://trip-z.in           # production
    //   FRONTEND_URL=https://staging.trip-z.in   # staging
    //   FRONTEND_URL=http://localhost:3000       # local frontend dev
    FRONTEND_URL: z
      .string()
      .url("FRONTEND_URL must be a valid URL")
      .default("http://localhost:3000"),

    // ---- Email / SMTP ----
    SMTP_HOST: z.string({ required_error: "SMTP_HOST is required" }).min(1),
    SMTP_PORT: z.coerce.number().int().positive().default(587),
    SMTP_SECURE: z
      .union([z.boolean(), z.enum(["true", "false"])])
      .transform((v) => v === true || v === "true")
      .default("false"),
    SMTP_USER: z.string({ required_error: "SMTP_USER is required" }).min(1),
    SMTP_PASS: z.string({ required_error: "SMTP_PASS is required" }).min(1),
    MAIL_FROM_NAME: z.string().default("Epic Wedplanner"),
    MAIL_FROM_ADDRESS: z
      .string({ required_error: "MAIL_FROM_ADDRESS is required" })
      .email("MAIL_FROM_ADDRESS must be a valid email"),

    // ---- RabbitMQ / asynchronous OTP email delivery ----
    RABBITMQ_URL: z.string().min(1).default("amqp://localhost"),
    RABBITMQ_OTP_QUEUE: z.string().min(1).default("epic-wedplanner.otp-emails"),
    RABBITMQ_PREFETCH: z.coerce.number().int().positive().default(5),
    RABBITMQ_RETRY_DELAY_MS: z.coerce.number().int().positive().default(5000),
    RABBITMQ_MAX_RETRIES: z.coerce.number().int().nonnegative().default(3),

    // ---- OTP policy ----
    OTP_LENGTH: z.coerce.number().int().min(4).max(10).default(6),
    OTP_TTL_MINUTES: z.coerce.number().int().positive().default(10),
    OTP_MAX_ATTEMPTS: z.coerce.number().int().positive().default(5),
    OTP_RESEND_COOLDOWN_SECONDS: z.coerce
      .number()
      .int()
      .nonnegative()
      .default(60),

    REGISTRATION_VERIFICATION_TOKEN_TTL_MINUTES: z.coerce
      .number().int().positive().default(30),

    // MSG91 OTP Widget: the frontend performs the OTP interaction and sends
    // its one-time access token to this backend during registration.
    MSG91_AUTH_KEY: z.string().min(10).optional(),
    MSG91_BASE_URL: z.string().url().default("https://api.msg91.com"),
    MSG91_TIMEOUT_MS: z.coerce.number().int().positive().default(10_000),

    // ---- Google OAuth ----
    GOOGLE_CLIENT_ID: z
      .string({ required_error: "GOOGLE_CLIENT_ID is required" })
      .min(10, "GOOGLE_CLIENT_ID looks invalid"),

    // ---- Google Calendar / Google Meet for vendor sales meetings ----
    // These belong to the dedicated Epic Wedplanner Google Workspace account,
    // not to an individual admin's Google Sign-In account. They are optional
    // until the sales-meeting integration is enabled.
    GOOGLE_CALENDAR_CLIENT_ID: z.string().min(10, "GOOGLE_CALENDAR_CLIENT_ID looks invalid").optional(),
    GOOGLE_CALENDAR_CLIENT_SECRET: z.string().min(1, "GOOGLE_CALENDAR_CLIENT_SECRET is required when Calendar is enabled").optional(),
    GOOGLE_CALENDAR_REDIRECT_URI: z.string().url("GOOGLE_CALENDAR_REDIRECT_URI must be a valid URL").optional(),
    GOOGLE_CALENDAR_REFRESH_TOKEN: z.string().min(20, "GOOGLE_CALENDAR_REFRESH_TOKEN looks invalid").optional(),
    GOOGLE_CALENDAR_ID: z.string().min(1, "GOOGLE_CALENDAR_ID is required when Calendar is enabled").optional(),

    // ---- Cloudinary (file uploads) ----
    CLOUDINARY_CLOUD_NAME: z
      .string({ required_error: "CLOUDINARY_CLOUD_NAME is required" })
      .min(1),
    CLOUDINARY_API_KEY: z
      .string({ required_error: "CLOUDINARY_API_KEY is required" })
      .min(1),
    CLOUDINARY_API_SECRET: z
      .string({ required_error: "CLOUDINARY_API_SECRET is required" })
      .min(1),
    UPLOAD_MAX_BYTES: z.coerce
      .number()
      .int()
      .positive()
      .default(5 * 1024 * 1024), // 5 MB

  })
  .refine((data) => data.JWT_ACCESS_SECRET !== data.JWT_REFRESH_SECRET, {
    message:
      "JWT_ACCESS_SECRET and JWT_REFRESH_SECRET must be different values",
    path: ["JWT_REFRESH_SECRET"],
  })
  .refine((data) => data.JWT_RESET_SECRET !== data.JWT_ACCESS_SECRET, {
    message: "JWT_RESET_SECRET must differ from JWT_ACCESS_SECRET",
    path: ["JWT_RESET_SECRET"],
  })
  .refine((data) => data.JWT_RESET_SECRET !== data.JWT_REFRESH_SECRET, {
    message: "JWT_RESET_SECRET must differ from JWT_REFRESH_SECRET",
    path: ["JWT_RESET_SECRET"],
  })
  .refine((data) => data.NODE_ENV !== "production" || data.PAYMENTS_MODE === "LIVE", {
    message: "PAYMENTS_MODE must be LIVE in production",
    path: ["PAYMENTS_MODE"],
  })
  .refine((data) => data.PAYMENTS_MODE !== "LIVE" || (data.RAZORPAY_KEY_ID && data.RAZORPAY_KEY_SECRET && data.RAZORPAY_WEBHOOK_SECRET), {
    message: "Razorpay key ID, key secret, and webhook secret are required in LIVE payment mode",
    path: ["RAZORPAY_KEY_ID"],
  })
  .refine((data) => !["staging", "production"].includes(data.NODE_ENV) || data.MSG91_AUTH_KEY, {
    message: "MSG91_AUTH_KEY is required in staging and production",
    path: ["MSG91_AUTH_KEY"],
  });

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  const fieldErrors = parsed.error.flatten().fieldErrors;
  console.error("[env] Invalid environment variables:");
  for (const [key, messages] of Object.entries(fieldErrors)) {
    console.error(`  - ${key}: ${messages.join(", ")}`);
  }
  process.exit(1);
}

export const env = Object.freeze(parsed.data);

// Staging is publicly deployed and must use the same secure cookies, limited
// error details, and production logging as production. The only intentional
// difference is that it may use Razorpay TEST mode and test credentials.
export const isStaging = env.NODE_ENV === "staging";
export const isProduction = env.NODE_ENV === "production" || isStaging;
export const isDevelopment = env.NODE_ENV === "development";
export const isTest = env.NODE_ENV === "test";
