# opencode-guard

A system-level backstop for OpenCode `provider.use` deny policies. It maps the API hosts of selected model providers
to `0.0.0.0` and `::` in `/etc/hosts`, so requests to them fail even if the provider is still selectable.

It is meant for these reports:

- [anomalyco/opencode#59080](https://github.com/anomalyco/opencode/issues/59080): a deny is not enforced.
- [anomalyco/opencode#52333](https://github.com/anomalyco/opencode/issues/52333): a deny is bypassed during a config
  or plugin reload.

This is a workaround. It does not patch OpenCode or fix either bug.

## Requirements

Linux with a POSIX shell, `sed`, `mktemp` and root access. The test also needs unprivileged user namespaces.

## Use

Review `hosts.txt` and remove any provider you want to keep. Then:

```sh
sudo sh install.sh
opencode service restart
```

To undo:

```sh
sudo sh install.sh remove
```

Running the installer again replaces its own block, so edits to `hosts.txt` take effect without duplicates. Other
lines in `/etc/hosts` are left as they are.

## Test

```sh
sh test.sh
```

The test works on a copy of `/etc/hosts` in a private mount namespace and does not change the system.

## Covered providers

Alibaba (DashScope and token plans), BytePlus, DeepSeek, MiniMax, ModelScope, Moonshot AI, Qiniu, SiliconFlow,
StepFun, Tencent, Volcengine, Xiaomi, Z.AI and Zhipu AI. The hostnames were taken from the provider catalog of
OpenCode 2.2.5.

## Limits

- The block applies to the whole machine, including browsers and other programs.
- Only the exact hostnames listed are blocked. New endpoints need to be added to `hosts.txt`.
- A client that uses an HTTP proxy resolves names at the proxy and is not blocked.
- Containers and virtual machines with their own `/etc/hosts` or DNS may not be covered.
- Models from these vendors that another service hosts (for example an aggregator) are still reachable.

## License

MIT. See `LICENSE`.
