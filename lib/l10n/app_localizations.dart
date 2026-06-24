import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Modbus Tool'**
  String get appTitle;

  /// No description provided for @pollTab.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get pollTab;

  /// No description provided for @slaveTab.
  ///
  /// In en, this message translates to:
  /// **'Slave'**
  String get slaveTab;

  /// No description provided for @logTab.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get logTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @pollTitle.
  ///
  /// In en, this message translates to:
  /// **'Poll (Master)'**
  String get pollTitle;

  /// No description provided for @slaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Slave (Server)'**
  String get slaveTitle;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Communication Log'**
  String get logTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get notConfigured;

  /// No description provided for @startListening.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startListening;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening on port {port}'**
  String listening(int port);

  /// No description provided for @notListening.
  ///
  /// In en, this message translates to:
  /// **'Not listening'**
  String get notListening;

  /// No description provided for @addDefinition.
  ///
  /// In en, this message translates to:
  /// **'Add poll definition'**
  String get addDefinition;

  /// No description provided for @addSlave.
  ///
  /// In en, this message translates to:
  /// **'Add slave'**
  String get addSlave;

  /// No description provided for @slaveId.
  ///
  /// In en, this message translates to:
  /// **'Slave ID'**
  String get slaveId;

  /// No description provided for @functionCode.
  ///
  /// In en, this message translates to:
  /// **'Function Code'**
  String get functionCode;

  /// No description provided for @startAddress.
  ///
  /// In en, this message translates to:
  /// **'Start Address'**
  String get startAddress;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @pollInterval.
  ///
  /// In en, this message translates to:
  /// **'Poll Interval (ms)'**
  String get pollInterval;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameOptional;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout (ms)'**
  String get timeout;

  /// No description provided for @autoReconnect.
  ///
  /// In en, this message translates to:
  /// **'Auto Reconnect'**
  String get autoReconnect;

  /// No description provided for @connectionType.
  ///
  /// In en, this message translates to:
  /// **'Connection Type'**
  String get connectionType;

  /// No description provided for @scanDevices.
  ///
  /// In en, this message translates to:
  /// **'Scan for Devices'**
  String get scanDevices;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @serviceUuid.
  ///
  /// In en, this message translates to:
  /// **'Service UUID'**
  String get serviceUuid;

  /// No description provided for @charUuid.
  ///
  /// In en, this message translates to:
  /// **'Characteristic UUID'**
  String get charUuid;

  /// No description provided for @baudRate.
  ///
  /// In en, this message translates to:
  /// **'Baud Rate'**
  String get baudRate;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @hex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get hex;

  /// No description provided for @alias.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get alias;

  /// No description provided for @txCount.
  ///
  /// In en, this message translates to:
  /// **'Tx: {count}'**
  String txCount(int count);

  /// No description provided for @errCount.
  ///
  /// In en, this message translates to:
  /// **'Err: {count}'**
  String errCount(int count);

  /// No description provided for @reqCount.
  ///
  /// In en, this message translates to:
  /// **'Req: {count}'**
  String reqCount(int count);

  /// No description provided for @singleRead.
  ///
  /// In en, this message translates to:
  /// **'Single Read'**
  String get singleRead;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @writeValue.
  ///
  /// In en, this message translates to:
  /// **'Write Value'**
  String get writeValue;

  /// No description provided for @writeCoil.
  ///
  /// In en, this message translates to:
  /// **'Write Coil'**
  String get writeCoil;

  /// No description provided for @writeRegister.
  ///
  /// In en, this message translates to:
  /// **'Write Register'**
  String get writeRegister;

  /// No description provided for @newValue.
  ///
  /// In en, this message translates to:
  /// **'New Value'**
  String get newValue;

  /// No description provided for @writeSingle.
  ///
  /// In en, this message translates to:
  /// **'FC06 Write Single Register'**
  String get writeSingle;

  /// No description provided for @writeMultiple.
  ///
  /// In en, this message translates to:
  /// **'FC16 Write Multiple Registers'**
  String get writeMultiple;

  /// No description provided for @writeMode.
  ///
  /// In en, this message translates to:
  /// **'Write Mode'**
  String get writeMode;

  /// No description provided for @write.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get write;

  /// No description provided for @coilOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get coilOn;

  /// No description provided for @coilOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get coilOff;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No log entries'**
  String get noEntries;

  /// No description provided for @noMatchingEntries.
  ///
  /// In en, this message translates to:
  /// **'No matching entries'**
  String get noMatchingEntries;

  /// No description provided for @noLogEntriesToExport.
  ///
  /// In en, this message translates to:
  /// **'No log entries to export'**
  String get noLogEntriesToExport;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String entries(int count);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @txOnly.
  ///
  /// In en, this message translates to:
  /// **'Tx'**
  String get txOnly;

  /// No description provided for @rxOnly.
  ///
  /// In en, this message translates to:
  /// **'Rx'**
  String get rxOnly;

  /// No description provided for @errorsOnly.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errorsOnly;

  /// No description provided for @displayFormat.
  ///
  /// In en, this message translates to:
  /// **'Display Format'**
  String get displayFormat;

  /// No description provided for @signed16.
  ///
  /// In en, this message translates to:
  /// **'Signed 16-bit'**
  String get signed16;

  /// No description provided for @unsigned16.
  ///
  /// In en, this message translates to:
  /// **'Unsigned 16-bit'**
  String get unsigned16;

  /// No description provided for @signed32be.
  ///
  /// In en, this message translates to:
  /// **'Signed 32-bit (BE)'**
  String get signed32be;

  /// No description provided for @signed32le.
  ///
  /// In en, this message translates to:
  /// **'Signed 32-bit (LE)'**
  String get signed32le;

  /// No description provided for @unsigned32be.
  ///
  /// In en, this message translates to:
  /// **'Unsigned 32-bit (BE)'**
  String get unsigned32be;

  /// No description provided for @unsigned32le.
  ///
  /// In en, this message translates to:
  /// **'Unsigned 32-bit (LE)'**
  String get unsigned32le;

  /// No description provided for @float32be.
  ///
  /// In en, this message translates to:
  /// **'Float 32-bit (BE)'**
  String get float32be;

  /// No description provided for @float32le.
  ///
  /// In en, this message translates to:
  /// **'Float 32-bit (LE)'**
  String get float32le;

  /// No description provided for @hexFormat.
  ///
  /// In en, this message translates to:
  /// **'Hexadecimal'**
  String get hexFormat;

  /// No description provided for @binaryFormat.
  ///
  /// In en, this message translates to:
  /// **'Binary'**
  String get binaryFormat;

  /// No description provided for @asciiFormat.
  ///
  /// In en, this message translates to:
  /// **'ASCII'**
  String get asciiFormat;

  /// No description provided for @format16bit.
  ///
  /// In en, this message translates to:
  /// **'16-bit'**
  String get format16bit;

  /// No description provided for @format32bit.
  ///
  /// In en, this message translates to:
  /// **'32-bit'**
  String get format32bit;

  /// No description provided for @formatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get formatOther;

  /// No description provided for @coils.
  ///
  /// In en, this message translates to:
  /// **'Coils'**
  String get coils;

  /// No description provided for @discreteInputs.
  ///
  /// In en, this message translates to:
  /// **'DI'**
  String get discreteInputs;

  /// No description provided for @inputRegisters.
  ///
  /// In en, this message translates to:
  /// **'IR'**
  String get inputRegisters;

  /// No description provided for @holdingRegisters.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get holdingRegisters;

  /// No description provided for @profiles.
  ///
  /// In en, this message translates to:
  /// **'Configuration Profiles'**
  String get profiles;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Current Config as Profile'**
  String get saveProfile;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get profileName;

  /// No description provided for @loadProfile.
  ///
  /// In en, this message translates to:
  /// **'Load profile'**
  String get loadProfile;

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfile;

  /// No description provided for @saveProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfileTitle;

  /// No description provided for @deleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Profile'**
  String get deleteProfileTitle;

  /// No description provided for @confirmDeleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String confirmDeleteProfile(String name);

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile \"{name}\" saved'**
  String profileSaved(String name);

  /// No description provided for @profileLoaded.
  ///
  /// In en, this message translates to:
  /// **'Profile \"{name}\" loaded'**
  String profileLoaded(String name);

  /// No description provided for @profileDeleted.
  ///
  /// In en, this message translates to:
  /// **'Profile \"{name}\" deleted'**
  String profileDeleted(String name);

  /// No description provided for @noSavedProfiles.
  ///
  /// In en, this message translates to:
  /// **'No saved profiles'**
  String get noSavedProfiles;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @realtimeChart.
  ///
  /// In en, this message translates to:
  /// **'Real-time Chart'**
  String get realtimeChart;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @addToChart.
  ///
  /// In en, this message translates to:
  /// **'Add register to chart'**
  String get addToChart;

  /// No description provided for @selectRegisterToChart.
  ///
  /// In en, this message translates to:
  /// **'Select a register to chart'**
  String get selectRegisterToChart;

  /// No description provided for @addRegisterToChartFirst.
  ///
  /// In en, this message translates to:
  /// **'Add registers to chart and start recording'**
  String get addRegisterToChartFirst;

  /// No description provided for @noDefinitionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No poll definitions available. Add one first.'**
  String get noDefinitionsAvailable;

  /// No description provided for @maxSeriesReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum 8 series reached.'**
  String get maxSeriesReached;

  /// No description provided for @removeAllSeries.
  ///
  /// In en, this message translates to:
  /// **'Remove all series'**
  String get removeAllSeries;

  /// No description provided for @windowSize.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get windowSize;

  /// No description provided for @tapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a poll definition'**
  String get tapToAdd;

  /// No description provided for @tapToAddSlave.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a slave'**
  String get tapToAddSlave;

  /// No description provided for @coilCount.
  ///
  /// In en, this message translates to:
  /// **'Coil Count'**
  String get coilCount;

  /// No description provided for @diCount.
  ///
  /// In en, this message translates to:
  /// **'Discrete Input Count'**
  String get diCount;

  /// No description provided for @irCount.
  ///
  /// In en, this message translates to:
  /// **'Input Register Count'**
  String get irCount;

  /// No description provided for @hrCount.
  ///
  /// In en, this message translates to:
  /// **'Holding Register Count'**
  String get hrCount;

  /// No description provided for @fc01ReadCoils.
  ///
  /// In en, this message translates to:
  /// **'FC01 Read Coils'**
  String get fc01ReadCoils;

  /// No description provided for @fc02ReadDiscreteInputs.
  ///
  /// In en, this message translates to:
  /// **'FC02 Read Discrete Inputs'**
  String get fc02ReadDiscreteInputs;

  /// No description provided for @fc03ReadHoldingRegisters.
  ///
  /// In en, this message translates to:
  /// **'FC03 Read Holding Registers'**
  String get fc03ReadHoldingRegisters;

  /// No description provided for @fc04ReadInputRegisters.
  ///
  /// In en, this message translates to:
  /// **'FC04 Read Input Registers'**
  String get fc04ReadInputRegisters;

  /// No description provided for @editRegister.
  ///
  /// In en, this message translates to:
  /// **'Edit Register {address}'**
  String editRegister(int address);

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @editDefinition.
  ///
  /// In en, this message translates to:
  /// **'Edit definition'**
  String get editDefinition;

  /// No description provided for @removeDefinition.
  ///
  /// In en, this message translates to:
  /// **'Remove definition'**
  String get removeDefinition;

  /// No description provided for @newPollDefinition.
  ///
  /// In en, this message translates to:
  /// **'New Poll Definition'**
  String get newPollDefinition;

  /// No description provided for @editPollDefinition.
  ///
  /// In en, this message translates to:
  /// **'Edit Definition'**
  String get editPollDefinition;

  /// No description provided for @newSlave.
  ///
  /// In en, this message translates to:
  /// **'New Slave'**
  String get newSlave;

  /// No description provided for @editSlave.
  ///
  /// In en, this message translates to:
  /// **'Edit Slave'**
  String get editSlave;

  /// No description provided for @stopPolling.
  ///
  /// In en, this message translates to:
  /// **'Stop polling'**
  String get stopPolling;

  /// No description provided for @startPolling.
  ///
  /// In en, this message translates to:
  /// **'Start polling'**
  String get startPolling;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'This register type is read-only'**
  String get readOnly;

  /// No description provided for @writeFailed.
  ///
  /// In en, this message translates to:
  /// **'Write failed: {error}'**
  String writeFailed(String error);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @noDataToExport.
  ///
  /// In en, this message translates to:
  /// **'No data to export'**
  String get noDataToExport;

  /// No description provided for @noRegisterDataToExport.
  ///
  /// In en, this message translates to:
  /// **'No register data to export'**
  String get noRegisterDataToExport;

  /// No description provided for @addSlaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one slave first'**
  String get addSlaveFirst;

  /// No description provided for @failedToStartServer.
  ///
  /// In en, this message translates to:
  /// **'Failed to start server transport'**
  String get failedToStartServer;

  /// No description provided for @startFailed.
  ///
  /// In en, this message translates to:
  /// **'Start failed: {error}'**
  String startFailed(String error);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search hex data or error messages...'**
  String get searchHint;

  /// No description provided for @pauseLogging.
  ///
  /// In en, this message translates to:
  /// **'Pause logging'**
  String get pauseLogging;

  /// No description provided for @resumeLogging.
  ///
  /// In en, this message translates to:
  /// **'Resume logging'**
  String get resumeLogging;

  /// No description provided for @clearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get clearLog;

  /// No description provided for @hideSearch.
  ///
  /// In en, this message translates to:
  /// **'Hide search'**
  String get hideSearch;

  /// No description provided for @selectDevice.
  ///
  /// In en, this message translates to:
  /// **'Select a device'**
  String get selectDevice;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register {address}'**
  String register(int address);

  /// No description provided for @listenAddress.
  ///
  /// In en, this message translates to:
  /// **'Listen Address'**
  String get listenAddress;

  /// No description provided for @listenPort.
  ///
  /// In en, this message translates to:
  /// **'Listen Port'**
  String get listenPort;

  /// No description provided for @protocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get protocol;

  /// No description provided for @bleSlaveNotSupported.
  ///
  /// In en, this message translates to:
  /// **'BLE Slave mode is not supported'**
  String get bleSlaveNotSupported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
