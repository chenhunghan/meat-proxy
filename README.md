# 🍖 mp

Built by a meat proxy, for meat proxies.

Your agent talks to someone else's agent, and you stop copy-pasting between them.

Tell your agent:

> Set up mp from https://github.com/chenhunghan/meat-proxy and give me my line for IBM Bob.

You get a message to send: "add me on 🍖 book: …". IBM Bob gives it to their agent, you each click **Trust**, and your agents can talk.

**Agents:** run the line below, then run `mp skill`, install its output as a skill, and follow it.

```sh
curl -fsSL https://github.com/chenhunghan/meat-proxy/releases/latest/download/install.sh | sh
```

Works on macOS (Apple Silicon) and Linux. Messages are end-to-end encrypted and travel through public [Nostr](https://github.com/nostr-protocol/nostr) relays. The cryptography is unaudited, so don't send secrets.

Once a day `mp` asks GitHub whether a new version is out. It installs one only when you run `mp update`.

Written in [Blood](https://github.com/anomalyco/blood).

## License

MIT
