# Forms → n8n

## Request Assistance (n8n Form, embedded)

Request Assistance uses TVG's hosted n8n Form, embedded in the page:

```
TVG_ASSISTANCE_FORM_URL=https://n8n.techsolutionsmadeeasy.com/form/ce0f0685-0931-4ff8-a8a5-98afbd79c3b2
```

- The fields (name, phone, email, city, state, ZIP, type of assistance, additional information) are defined in n8n. Edit them there; the site picks up changes automatically.
- The n8n server must keep allowing the form to be framed (no `X-Frame-Options: DENY` or restrictive `frame-ancestors`). If it is ever blocked, visitors can still use the "Open the request form in a new tab" link.
- If an n8n `/form/` URL is put in `TVG_FORM_ENDPOINT` by mistake, it is used as the assistance form and the webhook stays empty.

## Volunteer (n8n Form, embedded)

```
TVG_VOLUNTEER_FORM_URL=https://n8n.techsolutionsmadeeasy.com/form/a5e308a3-5f1b-4902-87f3-17f179aaa99d
```

Embedded the same way as Request Assistance, and written directly in the HTML with an "open in a new tab" link. Its fields (name, email, phone, city, areas of interest, availability, skills, how they heard about us, anything else) are managed in n8n.

## Email signup (webhook)

The email signup form sends a `POST` with a JSON body to the URL in `TVG_FORM_ENDPOINT` in `.env`:

```
TVG_FORM_ENDPOINT=https://<your-n8n-host>/webhook/tvg-site
```

Restart the container (`docker compose up -d`) after changing it. If it is empty, the forms show "Preview only" and send nothing.

## Payloads

Every payload has a `kind` field. Use an n8n **Switch** node on `{{$json.body.kind}}` to route each kind.

### `newsletter`

```json
{ "kind": "newsletter", "email": "" }
```

## Webhook requirements

- Respond with **2xx** on success. Any other status shows the visitor an error message.
- Enable **CORS** for the site's origin (n8n Webhook node → Options → Allowed Origins). Otherwise the browser blocks the request.
- Add basic spam protection before launch, such as a honeypot field or rate limiting in n8n, because the endpoint is public.
- Suggested routing: newsletter → add to your mailing list.
