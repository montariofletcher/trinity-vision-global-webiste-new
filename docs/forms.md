# Forms → n8n

## Request Assistance (n8n Form, embedded)

Request Assistance uses TVG's hosted n8n Form, embedded in the page:

```
TVG_ASSISTANCE_FORM_URL=https://n8n.techsolutionsmadeeasy.com/form/ce0f0685-0931-4ff8-a8a5-98afbd79c3b2
```

- The fields (name, phone, email, city, state, ZIP, type of assistance, additional information) are defined in n8n. Edit them there; the site picks up changes automatically.
- The n8n server must keep allowing the form to be framed (no `X-Frame-Options: DENY` or restrictive `frame-ancestors`). If it is ever blocked, visitors can still use the "Open the request form in a new tab" link.
- If an n8n `/form/` URL is put in `TVG_FORM_ENDPOINT` by mistake, it is used as the assistance form and the webhook stays empty.

## Volunteer and newsletter forms (webhook)

The volunteer and newsletter forms send a `POST` with a JSON body to the URL in `TVG_FORM_ENDPOINT` in `.env`:

```
TVG_FORM_ENDPOINT=https://<your-n8n-host>/webhook/tvg-site
```

Restart the container (`docker compose up -d`) after changing it. If it is empty, the forms show "Preview only" and send nothing.

## Payloads

Every payload has a `kind` field. Use an n8n **Switch** node on `{{$json.body.kind}}` to route each kind.

### `volunteer` (volunteer, goods, sponsor)

```json
{ "kind": "volunteer", "name": "", "phone": "", "email": "", "interest": "Volunteer at an outreach | Earn community service hours | Donate goods | Sponsor or partner | Bring a group or team", "details": "" }
```

### `newsletter`

```json
{ "kind": "newsletter", "email": "" }
```

## Webhook requirements

- Respond with **2xx** on success. Any other status shows the visitor an error message.
- Enable **CORS** for the site's origin (n8n Webhook node → Options → Allowed Origins). Otherwise the browser blocks the request.
- Add basic spam protection before launch, such as a honeypot field or rate limiting in n8n, because the endpoint is public.
- Suggested routing: volunteer → email the volunteer coordinator and add a row to a sheet; newsletter → add to your mailing list.
