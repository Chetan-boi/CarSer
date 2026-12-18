# CarSer
A multi-purpose parser written from scratch in pure Zsh
It reads TOML, JSON, INI, XML and YAML files and prints them as `key = value` lines.

# Installation
```zsh
git clone https://github.com/Chetan-boi/CarSer.git
cd CarSer
chmod +x bin/CarSer

mkdir -p ~/.local/bin
ln -sf "$PWD/bin/CarSer" ~/.local/bin/carser
```
Make sure `~/.local/bin` is on your `PATH`.

# Usage
Given a simple config.toml

```TOML
# Server Configuration
title = "TCP Server"

[database]
host = "127.0.0.1"
port = 5432
enabled = true
```

Run CarSer on this file 
```Zsh
carser config.toml
```

Output :
```text
database.enabled = true
database.host = "127.0.0.1"
database.port = 5432
title = "TCP Server"
```
