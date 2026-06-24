// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Modbus Tool';

  @override
  String get pollTab => 'Poll';

  @override
  String get slaveTab => 'Slave';

  @override
  String get logTab => 'Log';

  @override
  String get settingsTab => 'Settings';

  @override
  String get pollTitle => 'Poll (Master)';

  @override
  String get slaveTitle => 'Slave (Server)';

  @override
  String get logTitle => 'Communication Log';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connected => 'Connected';

  @override
  String get connecting => 'Connecting...';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connectionError => 'Connection Error';

  @override
  String get notConnected => 'Not connected';

  @override
  String get notConfigured => 'Not configured';

  @override
  String get startListening => 'Start';

  @override
  String get stopListening => 'Stop';

  @override
  String listening(int port) {
    return 'Listening on port $port';
  }

  @override
  String get notListening => 'Not listening';

  @override
  String get addDefinition => 'Add poll definition';

  @override
  String get addSlave => 'Add slave';

  @override
  String get slaveId => 'Slave ID';

  @override
  String get functionCode => 'Function Code';

  @override
  String get startAddress => 'Start Address';

  @override
  String get quantity => 'Quantity';

  @override
  String get pollInterval => 'Poll Interval (ms)';

  @override
  String get name => 'Name';

  @override
  String get nameOptional => 'Name (optional)';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get timeout => 'Timeout (ms)';

  @override
  String get autoReconnect => 'Auto Reconnect';

  @override
  String get connectionType => 'Connection Type';

  @override
  String get scanDevices => 'Scan for Devices';

  @override
  String get scanning => 'Scanning...';

  @override
  String get serviceUuid => 'Service UUID';

  @override
  String get charUuid => 'Characteristic UUID';

  @override
  String get baudRate => 'Baud Rate';

  @override
  String get address => 'Address';

  @override
  String get value => 'Value';

  @override
  String get hex => 'Hex';

  @override
  String get alias => 'Alias';

  @override
  String txCount(int count) {
    return 'Tx: $count';
  }

  @override
  String errCount(int count) {
    return 'Err: $count';
  }

  @override
  String reqCount(int count) {
    return 'Req: $count';
  }

  @override
  String get singleRead => 'Single Read';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get writeValue => 'Write Value';

  @override
  String get writeCoil => 'Write Coil';

  @override
  String get writeRegister => 'Write Register';

  @override
  String get newValue => 'New Value';

  @override
  String get writeSingle => 'FC06 Write Single Register';

  @override
  String get writeMultiple => 'FC16 Write Multiple Registers';

  @override
  String get writeMode => 'Write Mode';

  @override
  String get write => 'Write';

  @override
  String get coilOn => 'ON';

  @override
  String get coilOff => 'OFF';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get update => 'Update';

  @override
  String get add => 'Add';

  @override
  String get clear => 'Clear';

  @override
  String get search => 'Search';

  @override
  String get export => 'Export';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get noEntries => 'No log entries';

  @override
  String get noMatchingEntries => 'No matching entries';

  @override
  String get noLogEntriesToExport => 'No log entries to export';

  @override
  String entries(int count) {
    return '$count entries';
  }

  @override
  String get all => 'All';

  @override
  String get txOnly => 'Tx';

  @override
  String get rxOnly => 'Rx';

  @override
  String get errorsOnly => 'Errors';

  @override
  String get displayFormat => 'Display Format';

  @override
  String get signed16 => 'Signed 16-bit';

  @override
  String get unsigned16 => 'Unsigned 16-bit';

  @override
  String get signed32be => 'Signed 32-bit (BE)';

  @override
  String get signed32le => 'Signed 32-bit (LE)';

  @override
  String get unsigned32be => 'Unsigned 32-bit (BE)';

  @override
  String get unsigned32le => 'Unsigned 32-bit (LE)';

  @override
  String get float32be => 'Float 32-bit (BE)';

  @override
  String get float32le => 'Float 32-bit (LE)';

  @override
  String get hexFormat => 'Hexadecimal';

  @override
  String get binaryFormat => 'Binary';

  @override
  String get asciiFormat => 'ASCII';

  @override
  String get format16bit => '16-bit';

  @override
  String get format32bit => '32-bit';

  @override
  String get formatOther => 'Other';

  @override
  String get coils => 'Coils';

  @override
  String get discreteInputs => 'DI';

  @override
  String get inputRegisters => 'IR';

  @override
  String get holdingRegisters => 'HR';

  @override
  String get profiles => 'Configuration Profiles';

  @override
  String get saveProfile => 'Save Current Config as Profile';

  @override
  String get profileName => 'Profile name';

  @override
  String get loadProfile => 'Load profile';

  @override
  String get deleteProfile => 'Delete profile';

  @override
  String get saveProfileTitle => 'Save Profile';

  @override
  String get deleteProfileTitle => 'Delete Profile';

  @override
  String confirmDeleteProfile(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String profileSaved(String name) {
    return 'Profile \"$name\" saved';
  }

  @override
  String profileLoaded(String name) {
    return 'Profile \"$name\" loaded';
  }

  @override
  String profileDeleted(String name) {
    return 'Profile \"$name\" deleted';
  }

  @override
  String get noSavedProfiles => 'No saved profiles';

  @override
  String get active => 'Active';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get chinese => 'Chinese';

  @override
  String get systemDefault => 'System Default';

  @override
  String get realtimeChart => 'Real-time Chart';

  @override
  String get record => 'Record';

  @override
  String get stop => 'Stop';

  @override
  String get addToChart => 'Add register to chart';

  @override
  String get selectRegisterToChart => 'Select a register to chart';

  @override
  String get addRegisterToChartFirst =>
      'Add registers to chart and start recording';

  @override
  String get noDefinitionsAvailable =>
      'No poll definitions available. Add one first.';

  @override
  String get maxSeriesReached => 'Maximum 8 series reached.';

  @override
  String get removeAllSeries => 'Remove all series';

  @override
  String get windowSize => 'Window';

  @override
  String get tapToAdd => 'Tap + to add a poll definition';

  @override
  String get tapToAddSlave => 'Tap + to add a slave';

  @override
  String get coilCount => 'Coil Count';

  @override
  String get diCount => 'Discrete Input Count';

  @override
  String get irCount => 'Input Register Count';

  @override
  String get hrCount => 'Holding Register Count';

  @override
  String get fc01ReadCoils => 'FC01 Read Coils';

  @override
  String get fc02ReadDiscreteInputs => 'FC02 Read Discrete Inputs';

  @override
  String get fc03ReadHoldingRegisters => 'FC03 Read Holding Registers';

  @override
  String get fc04ReadInputRegisters => 'FC04 Read Input Registers';

  @override
  String editRegister(int address) {
    return 'Edit Register $address';
  }

  @override
  String get set => 'Set';

  @override
  String get editDefinition => 'Edit definition';

  @override
  String get removeDefinition => 'Remove definition';

  @override
  String get newPollDefinition => 'New Poll Definition';

  @override
  String get editPollDefinition => 'Edit Definition';

  @override
  String get newSlave => 'New Slave';

  @override
  String get editSlave => 'Edit Slave';

  @override
  String get stopPolling => 'Stop polling';

  @override
  String get startPolling => 'Start polling';

  @override
  String get readOnly => 'This register type is read-only';

  @override
  String writeFailed(String error) {
    return 'Write failed: $error';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get noDataToExport => 'No data to export';

  @override
  String get noRegisterDataToExport => 'No register data to export';

  @override
  String get addSlaveFirst => 'Add at least one slave first';

  @override
  String get failedToStartServer => 'Failed to start server transport';

  @override
  String startFailed(String error) {
    return 'Start failed: $error';
  }

  @override
  String get searchHint => 'Search hex data or error messages...';

  @override
  String get pauseLogging => 'Pause logging';

  @override
  String get resumeLogging => 'Resume logging';

  @override
  String get clearLog => 'Clear log';

  @override
  String get hideSearch => 'Hide search';

  @override
  String get selectDevice => 'Select a device';

  @override
  String get device => 'Device';

  @override
  String register(int address) {
    return 'Register $address';
  }

  @override
  String get listenAddress => 'Listen Address';

  @override
  String get listenPort => 'Listen Port';

  @override
  String get protocol => 'Protocol';

  @override
  String get bleSlaveNotSupported => 'BLE Slave mode is not supported';
}
