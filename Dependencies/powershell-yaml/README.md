# Bundled powershell-yaml placeholder

This directory is intentionally included so the module has the expected dependency path:

```text
Dependencies/powershell-yaml/
```

Before runtime YAML parsing will work, copy the real `powershell-yaml` module files into this folder, including either:

```text
powershell-yaml.psd1
powershell-yaml.psm1
```

This placeholder does not implement YAML parsing. The module does not install dependencies automatically and does not rely on a globally installed `powershell-yaml` module.
