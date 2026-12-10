# CarSer

A TOML parser wirtten from scratch in pure Zsh

# Installation

```Zsh
git clone [https://github.com/Chetan-boi/CarSer.git](https://github.com/Chetan-boi/CarSer.git)
cd CarSer
chmod +x bin/CarSer

ln -sf "bin/CarSer" ~/.local/bin/carser
```

or 
```Zsh
./bin/carser path/to/config.toml
```

if you dont want to `install`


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
<!-- TODO: Write output -->
```text
```
