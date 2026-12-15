# Forms → n8n webhook

All three forms on the site send a `POST` with a JSON body to the URL in `TVG_FORM_ENDPOINT` in `.env`:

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

### `assistance` (request assistance; treat as sensitive)

```json
{ "kind": "assistance", "name": "", "phone": "", "area": "", "need": "Food or groceries | Clothing or shoes | Toiletries | School supplies | Emergency help (fire, storm) | Something else", "details": "" }
```

### `newsletter`

```json
{ "kind": "newsletter", "email": "" }
```

## Webhook requirements

- Respond with **2xx** on success. Any other status shows the visitor an error message.
- Enable **CORS** for the site's origin (n8n Webhook node → Options → Allowed Origins). Otherwise the browser blocks the request.
- Add basic spam protection before launch, such as a honeypot field or rate limiting in n8n, because the endpoint is public.
- Suggested routing: volunteer → email the volunteer coordinator and add a row to a sheet; assistance → private notification only (no public channels); newsletter → add to your mailing list.
