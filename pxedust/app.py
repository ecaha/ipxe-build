from flask import Flask, request, Response
import dns.resolver

app = Flask(__name__)


@app.get("/")
def get_txt():
    name = request.args.get("name") or request.args.get("dns") or request.args.get("host")
    if not name:
        return Response("Missing query parameter 'name'", status=400, mimetype="text/plain")

    try:
        answers = dns.resolver.resolve(name, 'TXT')
    except Exception as e:
        return Response(f"Error: {e}", status=502, mimetype="text/plain")

    lines = []
    for rdata in answers:
        # A TXT record can have multiple strings; join them
        txt = ''.join([part.decode('utf-8') if isinstance(part, bytes) else part for part in rdata.strings])
        if '=' in txt:
            key, value = txt.split('=', 1)
        elif ':' in txt:
            key, value = txt.split(':', 1)
        else:
            key, value = txt, ''
        lines.append(f"Key: {key.strip()}, Value: {value.strip()}")

    body = "\n".join(lines) if lines else ""
    return Response(body, mimetype="text/plain")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
