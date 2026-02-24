# Modbus Tool App - Design Document

**Date:** 2026-02-24
**Platform:** Flutter (iOS + Android)
**State Management:** Riverpod
**Language:** Chinese/English bilingual (Flutter i18n)

## Overview

A professional Modbus testing tool for mobile devices, implementing both **Modbus Poll (Master)** and **Modbus Slave (Server)** functionality. The app provides a desktop-tool-class feature set with a mobile-optimized UI.

## Architecture

4-layer architecture with a unified custom Modbus protocol layer:

```
UI Layer → State Layer (Riverpod) → Service Layer → Protocol + Transport Layer
```

### Layer Responsibilities

- **UI Layer**: Pages, widgets, dialogs — mobile-optimized professional tool UI
- **State Layer**: Riverpod providers managing connection state, poll data, slave data, logs
- **Service Layer**: ModbusMaster (polling/read/write) and ModbusSlave (listen/respond) logic
- **Protocol Layer**: Shared PDU codec, TCP ADU (MBAP), RTU ADU (Address + CRC16)
- **Transport Layer**: Pluggable interface — TCP Socket, UDP Socket, RTU over TCP/UDP, BLE Serial

## Connection Types

| Type | Description | Master | Slave |
|------|-------------|--------|-------|
| Modbus TCP/IP | Standard TCP, default port 502 | Yes | Yes |
| Modbus UDP/IP | Connectionless UDP variant | Yes | Yes |
| RTU over TCP | RTU frames over TCP socket (for serial gateways) | Yes | Yes |
| RTU over UDP | RTU frames over UDP socket | Yes | Yes |
| BLE Serial | Modbus RTU via BLE-to-RS485 adapters | Yes | Yes |

## Modbus Protocol Layer

### Supported Function Codes

| FC | Name | Data Area |
|----|------|-----------|
| 01 | Read Coils | Coils (0x) |
| 02 | Read Discrete Inputs | Discrete Inputs (1x) |
| 03 | Read Holding Registers | Holding Registers (4x) |
| 04 | Read Input Registers | Input Registers (3x) |
| 05 | Write Single Coil | Coils (0x) |
| 06 | Write Single Register | Holding Registers (4x) |
| 15 | Write Multiple Coils | Coils (0x) |
| 16 | Write Multiple Registers | Holding Registers (4x) |

### ADU Formats

- **Modbus TCP**: MBAP Header (Transaction ID 2B + Protocol ID 2B + Length 2B + Unit ID 1B) + PDU
- **Modbus RTU**: Slave Address 1B + PDU + CRC16 2B
- **RTU over TCP/UDP**: RTU frame sent over TCP/UDP socket (no MBAP header, with CRC)

### Transport Interface

```dart
abstract class ModbusTransport {
  Future<void> connect(ModbusConnectionParams params);
  Future<void> disconnect();
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration timeout});
  Stream<Uint8List> get incomingData; // For Slave mode
  bool get isConnected;
}
```

Implementations: `TcpTransport`, `UdpTransport`, `RtuOverTcpTransport`, `BleTransport`

## Poll (Master) Feature

### Core Concepts

- A "Poll session" = one connection + multiple "read definitions" (tabs)
- Each read definition: Slave ID, Function Code, Start Address, Quantity, Poll Rate (ms)

### UI Layout

- Connection status bar (top)
- Tab bar for multiple read definitions
- Register data table: Address | Value (Dec) | Value (Hex) | Alias
- Status bar (bottom): Tx count, Error count, Pause/Resume, Single Read

### Data Display Formats (per cell, long-press to switch)

- Signed/Unsigned 16-bit integer
- Signed/Unsigned 32-bit integer (Big/Little Endian, word order selectable)
- 32-bit Float (Big/Little Endian)
- Hex
- Binary
- ASCII

### Write Operations

- Tap a register row → write dialog
- Support write single (FC05/FC06) and write multiple (FC15/FC16)

### Poll Control

- Configurable poll interval (ms)
- Pause / Resume / Single Read

## Slave (Server) Feature

### Core Concepts

- App listens as a Modbus Slave device, responding to Master requests
- Support multiple Slave IDs (one per tab)
- Users can manually edit register/coil values

### Data Model Per Slave Instance

- Coils (0x): up to 65536, read/write
- Discrete Inputs (1x): up to 65536, read-only
- Input Registers (3x): up to 65536, read-only
- Holding Registers (4x): up to 65536, read/write

### UI Layout

- Listen status bar (top): protocol, port, active connections count
- Tab bar for multiple Slave IDs
- Data area selector: Coils | DI | IR | HR
- Register data table: Address | Value (Dec) | Value (Hex) | Alias
- Status bar (bottom): request count, error count

### Key Interactions

- Tap value cell → edit value inline (simulate device data)
- Auto-increment mode: registers can auto-increment/decrement/random for dynamic simulation
- Master write requests auto-update values with highlight animation

## Communication Log

- Each entry: Timestamp + Direction (Tx/Rx/Err) + Raw Hex data
- Filters: All | Tx only | Rx only | Errors only
- Controls: Clear, Pause, Search
- Memory limit: 10,000 entries max, auto-scroll

## Real-time Chart

- Select up to 8 registers for real-time trend plotting
- X-axis: time, Y-axis: value
- Zoom, pan, auto-scale
- Library: `fl_chart`

## Data Export

- Export to CSV (register snapshot or historical data)
- System share sheet for file distribution
- Content: timestamp, address, value, alias

## Connection Management

### Configuration UI

- Connection type selector: TCP / UDP / RTU over TCP / BLE
- TCP/UDP: IP, Port, Timeout, Auto-reconnect toggle
- BLE: Device scan, Service/Characteristic UUID, Baud rate

### Configuration Persistence

- JSON format via local file storage
- Saves: connection params, read definitions (address/FC/quantity/alias), Slave data area initial values
- Multiple named profiles with switch/import/export
- Auto-restore last used configuration on app launch

## App Navigation

Bottom navigation bar with 4 tabs:

```
[Poll] [Slave] [Log] [Settings]
```

## Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `flutter_blue_plus` | BLE communication |
| `fl_chart` | Real-time charts |
| `shared_preferences` | Simple config storage |
| `path_provider` | File system access |
| `share_plus` | System share sheet |
| `flutter_localizations` | i18n support |
| `intl` | i18n message formatting |
| `freezed` / `json_serializable` | Immutable models + JSON serialization |
