# Windows User Migration Script

A Windows batch script to simplify user profile migration and management. This tool helps administrators move user data to a new drive, update registry paths, manage the Administrator account, and safely delete old user profiles.

## Features

- Enable or disable the Administrator account.
- Copy user files from one drive to another.
- Update registry paths (`Default`, `ProfilesDirectory`, `Public`) to reflect the new location.
- Update `ProfileImagePath` for all existing users automatically.
- Delete old user data safely after migration.

## Usage

1. Run the script as Administrator.
2. Follow the menu options:
   - **Enable/Disable Administrator**: Manage the built-in admin account.
   - **Copy User Files to Another Drive**: Move user profiles and update registry paths.
   - **Delete Old User Data**: Remove old `Users` folder after confirming.
   - **Exit**: Close the script.

> ⚠️ Always back up important data before performing migrations or deletions.

## Requirements

- Windows 10 or 11
- Administrator privileges
- CMD with elevated permissions

## License

This project is open source. Use and modify at your own risk.
