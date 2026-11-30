<div align="center">
  <img src="./public/brand/mark-512.png" width="100" />

  <h1 align="center">RDK Site</h1>

[Website](https://rdk.omni.dev) | [Docs](https://docs.omni.dev/products/rdk) | [Discord](https://discord.gg/omnidotdev) | [X](https://x.com/omnidotdev) | [Threads](https://www.threads.com/@omnidotdev)

</div>

Marketing site for [RDK](https://github.com/omnidotdev/rdk), the React-first framework for building web-based XR experiences, from AR to VR, through one unified API powered by Three.js and react-three-fiber. Live at [rdk.omni.dev](https://rdk.omni.dev).

## Development

```bash
bun install
bun dev
```

### Brand Kit

The logo, favicons, and app icons come from the Omni product catalog (omni-api owns every product logo), not from hand-kept files. `bun brand:sync` pulls the kit for the `productId` in `src/lib/config/app.config.ts` into `public/brand/` (and copies the favicon to `public/favicon.ico`). The output is committed, so builds never depend on the network.

```sh
bun brand:sync
```

Run it again whenever the logo changes in the catalog, then commit `public/brand/` and `public/favicon.ico`. A failed sync prints a warning and keeps the committed kit.

## License

The code in this repository is licensed under Apache 2.0, &copy; [Omni LLC](https://omni.dev). See [LICENSE.md](LICENSE.md) for more information.
