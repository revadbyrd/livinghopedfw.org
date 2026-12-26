// Emails the office that new Feeding Hope forms are waiting. The email says how many
// and links to the sign-in page. It never holds anything a family wrote.
import nodemailer from 'nodemailer';
import postgres from 'postgres';

function setting(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`${name} is not set`);
  return value;
}

Deno.serve(async (request) => {
  if (request.headers.get('x-alert-key') !== setting('ALERT_KEY')) {
    return new Response('Not allowed', {status: 401});
  }

  const sql = postgres(setting('SUPABASE_DB_URL'), {max: 1, prepare: false});
  try {
    // If the email fails, the forms stay unmarked and the next run tries again.
    await sql.begin(async (tx) => {
      const {count} = await tx`
        insert into private.feeding_hope_alerts (submission_id)
        select id from public.feeding_hope_submissions s
        where not exists (select 1 from private.feeding_hope_alerts a where a.submission_id = s.id)
        on conflict do nothing`;
      if (count > 0) await sendAlert(count);
    });
    return new Response(null, {status: 204});
  } catch (error) {
    console.error('The alert was not sent:', error instanceof Error ? error.message : error);
    return new Response('The alert was not sent', {status: 500});
  } finally {
    await sql.end();
  }
});

async function sendAlert(count: number) {
  const from = setting('SMTP_USER');
  const mail = nodemailer.createTransport({
    host: setting('SMTP_HOST'),
    // Supabase blocks port 587, so this uses 465, which is encrypted from the start.
    port: 465,
    secure: true,
    auth: {user: from, pass: setting('SMTP_PASSWORD')},
    connectionTimeout: 15000,
    greetingTimeout: 15000,
    socketTimeout: 15000,
  });
  const forms = count === 1 ? 'A new Feeding Hope form is' : `${count} new Feeding Hope forms are`;
  await mail.sendMail({
    from: {name: 'Living HOPE Services', address: from},
    to: setting('ALERT_TO'),
    subject: count === 1 ? 'New Feeding Hope form' : `${count} new Feeding Hope forms`,
    text: `${forms} waiting.

Sign in to read ${count === 1 ? 'it' : 'them'}:
${setting('SITE_URL')}/records

To protect families' privacy, this email leaves out their details.
`,
  });
}
