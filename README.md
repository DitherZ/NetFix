# NetFix - Kali Linux WiFi/Network Troubleshooting Tool

NetFix is a powerful and user-friendly command-line tool designed for troubleshooting WiFi and network issues on **Kali Linux**. It provides a suite of utilities to manage, diagnose, and fix common network problems with ease.


# Features

- **Restart NetworkManager**: Quickly restart the NetworkManager service.
- **Reload WiFi Drivers**: Reload WiFi drivers to resolve connectivity issues.
- **Restart Networking Services**: Restart all networking services.
- **Reset Network Interfaces**: Reset the specified network interface.
- **Scan for Networks**: Scan for available WiFi networks.
- **Check WiFi Status**: Check the current status of WiFi.
- **Clear DNS Cache**: Clear the system's DNS cache.
- **Restart DHCP Client**: Restart the DHCP client to renew IP addresses.
- **Kill Conflicting Processes**: Kill processes that may interfere with network operations.
- **Toggle Monitor Mode & Airgeddon**: Switch between monitor and managed modes, and start/stop Airgeddon.
- **Run All Fixes**: Execute all troubleshooting steps in sequence.

---

# Installation

  1. **Clone the Repository**:
```bash
git clone https://github.com/BlackFlame444/netfix.git
cd netfix
```
  2. **Make the Script Executable**:
```bash
chmod +x netfix.sh
```
  3. **Run the Script**:
```bash
sudo bash netfix.sh
```
**On the first run, the script will**:
  - Install all required dependencies.
  - Create a symlink in /usr/bin/ so you can run the tool from anywhere using 'netfix'.

---

# Usage
  **After installation, simply run**:
  ```bash
netfix
```
![ksnip_20250321-090914](https://github.com/user-attachments/assets/28bba6f9-3565-4ebb-9087-191f149e9e91)

---

# Credits
Script Author: BlackFlame444
GitHub: https://www.github.com/BlackFlame444

Airgeddon: https://github.com/v1s1t0r1sh3r3/airgeddon

---

# License

> MIT License
>
> Copyright © 2025 BlackFlame444
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.
