# CarSer
A TOML parser wirtten from scratch in pure Zsh

# Features
- Supports comments (Both inline and full-line)
- Understands Quotes
- Shows errors with line numbers
- Catches duplicate keys and tables

# Installation

```Zsh
git clone https://github.com/Chetan-boi/CarSer.git
cd CarSer
chmod +x bin/CarSer

ln -sf "$PWD/bin/CarSer" ~/.local/bin/carser
```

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
