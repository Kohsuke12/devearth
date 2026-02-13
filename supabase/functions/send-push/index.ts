import { createClient } from 'jsr:@supabase/supabase-js@2';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')!;

const supabase = createClient(supabaseUrl, serviceRoleKey);

Deno.serve(async (req) => {
  try {
    const body = (await req.json()) as Record<string, unknown>;
    const projectId = body.projectId as string;
    const title = (body.title as string | undefined) ?? 'devearth通知';
    const message = (body.message as string | undefined) ?? '更新があります';

    const { data: tokens, error } = await supabase
      .from('device_tokens')
      .select('token')
      .limit(500);

    if (error) {
      throw error;
    }

    const tokenList = (tokens ?? []).map((t) => t.token as string).filter(Boolean);
    if (tokenList.length === 0) {
      return new Response(JSON.stringify({ ok: true, sent: 0 }), {
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const payload = {
      registration_ids: tokenList,
      notification: {
        title,
        body: message,
      },
      data: {
        projectId,
      },
    };

    const fcmRes = await fetch('https://fcm.googleapis.com/fcm/send', {
      method: 'POST',
      headers: {
        Authorization: `key=${fcmServerKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });

    const fcmText = await fcmRes.text();

    return new Response(
      JSON.stringify({ ok: fcmRes.ok, status: fcmRes.status, response: fcmText }),
      { headers: { 'Content-Type': 'application/json' } },
    );
  } catch (e) {
    return new Response(JSON.stringify({ ok: false, error: String(e) }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
