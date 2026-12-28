-- The public Contact Us form no longer asks for a subject. Preserve the
-- existing column and historical values while allowing new four-field forms.
ALTER TABLE "contact_messages" ALTER COLUMN "subject" DROP NOT NULL;
