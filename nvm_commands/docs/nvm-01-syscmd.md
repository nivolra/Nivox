## List of commands

- sys-life
## Ideas

- Provide users with a message that changes with the duration of their system.
- Be funny OR informative about it.
## Known Limits

- Reading the HOME of a user is technically not the system's age...
- Eventually running out of messages.
## Examples
### Direct usage

```bash
notify-send "Your voice. Your expression." "$(sys-life)"
```
### Terminal Startup

```bash
echo -e "--- sys-life command --- \n sys-life" >> "$HOME/.bashrc"
```
## Authors

- Nivolra al. "Olsen"