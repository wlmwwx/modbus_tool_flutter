// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Modbus 工具';

  @override
  String get pollTab => '轮询';

  @override
  String get slaveTab => '从站';

  @override
  String get logTab => '日志';

  @override
  String get settingsTab => '设置';

  @override
  String get pollTitle => '轮询 (主站)';

  @override
  String get slaveTitle => '从站 (服务器)';

  @override
  String get logTitle => '通信日志';

  @override
  String get settingsTitle => '设置';

  @override
  String get connect => '连接';

  @override
  String get disconnect => '断开';

  @override
  String get connected => '已连接';

  @override
  String get connecting => '连接中...';

  @override
  String get disconnected => '未连接';

  @override
  String get connectionError => '连接错误';

  @override
  String get notConnected => '未连接';

  @override
  String get notConfigured => '未配置';

  @override
  String get startListening => '启动';

  @override
  String get stopListening => '停止';

  @override
  String listening(int port) {
    return '正在监听端口 $port';
  }

  @override
  String get notListening => '未监听';

  @override
  String get addDefinition => '添加轮询定义';

  @override
  String get addSlave => '添加从站';

  @override
  String get slaveId => '从站 ID';

  @override
  String get functionCode => '功能码';

  @override
  String get startAddress => '起始地址';

  @override
  String get quantity => '数量';

  @override
  String get pollInterval => '轮询间隔 (ms)';

  @override
  String get name => '名称';

  @override
  String get nameOptional => '名称 (可选)';

  @override
  String get host => '主机地址';

  @override
  String get port => '端口';

  @override
  String get timeout => '超时 (ms)';

  @override
  String get autoReconnect => '自动重连';

  @override
  String get connectionType => '连接类型';

  @override
  String get scanDevices => '扫描设备';

  @override
  String get scanning => '扫描中...';

  @override
  String get serviceUuid => 'Service UUID';

  @override
  String get charUuid => 'Characteristic UUID';

  @override
  String get baudRate => '波特率';

  @override
  String get address => '地址';

  @override
  String get value => '值';

  @override
  String get hex => '十六进制';

  @override
  String get alias => '别名';

  @override
  String txCount(int count) {
    return '发送: $count';
  }

  @override
  String errCount(int count) {
    return '错误: $count';
  }

  @override
  String reqCount(int count) {
    return '请求: $count';
  }

  @override
  String get singleRead => '单次读取';

  @override
  String get pause => '暂停';

  @override
  String get resume => '继续';

  @override
  String get writeValue => '写入值';

  @override
  String get writeCoil => '写入线圈';

  @override
  String get writeRegister => '写入寄存器';

  @override
  String get newValue => '新值';

  @override
  String get writeSingle => 'FC06 写单个寄存器';

  @override
  String get writeMultiple => 'FC16 写多个寄存器';

  @override
  String get writeMode => '写入模式';

  @override
  String get write => '写入';

  @override
  String get coilOn => '开';

  @override
  String get coilOff => '关';

  @override
  String get cancel => '取消';

  @override
  String get ok => '确定';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get update => '更新';

  @override
  String get add => '添加';

  @override
  String get clear => '清除';

  @override
  String get search => '搜索';

  @override
  String get export => '导出';

  @override
  String get exportCsv => '导出 CSV';

  @override
  String get noEntries => '暂无日志';

  @override
  String get noMatchingEntries => '无匹配记录';

  @override
  String get noLogEntriesToExport => '没有可导出的日志';

  @override
  String entries(int count) {
    return '$count 条记录';
  }

  @override
  String get all => '全部';

  @override
  String get txOnly => '发送';

  @override
  String get rxOnly => '接收';

  @override
  String get errorsOnly => '错误';

  @override
  String get displayFormat => '显示格式';

  @override
  String get signed16 => '有符号 16 位';

  @override
  String get unsigned16 => '无符号 16 位';

  @override
  String get signed32be => '有符号 32 位 (大端)';

  @override
  String get signed32le => '有符号 32 位 (小端)';

  @override
  String get unsigned32be => '无符号 32 位 (大端)';

  @override
  String get unsigned32le => '无符号 32 位 (小端)';

  @override
  String get float32be => '浮点 32 位 (大端)';

  @override
  String get float32le => '浮点 32 位 (小端)';

  @override
  String get hexFormat => '十六进制';

  @override
  String get binaryFormat => '二进制';

  @override
  String get asciiFormat => 'ASCII';

  @override
  String get format16bit => '16 位';

  @override
  String get format32bit => '32 位';

  @override
  String get formatOther => '其他';

  @override
  String get coils => '线圈';

  @override
  String get discreteInputs => '离散输入';

  @override
  String get inputRegisters => '输入寄存器';

  @override
  String get holdingRegisters => '保持寄存器';

  @override
  String get profiles => '配置文件';

  @override
  String get saveProfile => '保存当前配置';

  @override
  String get profileName => '配置名称';

  @override
  String get loadProfile => '加载配置';

  @override
  String get deleteProfile => '删除配置';

  @override
  String get saveProfileTitle => '保存配置';

  @override
  String get deleteProfileTitle => '删除配置';

  @override
  String confirmDeleteProfile(String name) {
    return '确认删除配置 \"$name\"？';
  }

  @override
  String profileSaved(String name) {
    return '配置 \"$name\" 已保存';
  }

  @override
  String profileLoaded(String name) {
    return '配置 \"$name\" 已加载';
  }

  @override
  String profileDeleted(String name) {
    return '配置 \"$name\" 已删除';
  }

  @override
  String get noSavedProfiles => '暂无已保存的配置';

  @override
  String get active => '当前使用';

  @override
  String get language => '语言';

  @override
  String get english => 'English';

  @override
  String get chinese => '中文';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get realtimeChart => '实时图表';

  @override
  String get record => '录制';

  @override
  String get stop => '停止';

  @override
  String get addToChart => '添加到图表';

  @override
  String get selectRegisterToChart => '选择要添加到图表的寄存器';

  @override
  String get addRegisterToChartFirst => '添加寄存器到图表并开始录制';

  @override
  String get noDefinitionsAvailable => '没有可用的轮询定义，请先添加。';

  @override
  String get maxSeriesReached => '最多支持 8 条曲线。';

  @override
  String get removeAllSeries => '移除所有曲线';

  @override
  String get windowSize => '时间窗口';

  @override
  String get tapToAdd => '点击 + 添加轮询定义';

  @override
  String get tapToAddSlave => '点击 + 添加从站';

  @override
  String get coilCount => '线圈数量';

  @override
  String get diCount => '离散输入数量';

  @override
  String get irCount => '输入寄存器数量';

  @override
  String get hrCount => '保持寄存器数量';

  @override
  String get fc01ReadCoils => 'FC01 读线圈';

  @override
  String get fc02ReadDiscreteInputs => 'FC02 读离散输入';

  @override
  String get fc03ReadHoldingRegisters => 'FC03 读保持寄存器';

  @override
  String get fc04ReadInputRegisters => 'FC04 读输入寄存器';

  @override
  String editRegister(int address) {
    return '编辑寄存器 $address';
  }

  @override
  String get set => '设置';

  @override
  String get editDefinition => '编辑定义';

  @override
  String get removeDefinition => '删除定义';

  @override
  String get newPollDefinition => '新建轮询定义';

  @override
  String get editPollDefinition => '编辑定义';

  @override
  String get newSlave => '新建从站';

  @override
  String get editSlave => '编辑从站';

  @override
  String get stopPolling => '停止轮询';

  @override
  String get startPolling => '开始轮询';

  @override
  String get readOnly => '此寄存器类型为只读';

  @override
  String writeFailed(String error) {
    return '写入失败: $error';
  }

  @override
  String exportFailed(String error) {
    return '导出失败: $error';
  }

  @override
  String get noDataToExport => '没有可导出的数据';

  @override
  String get noRegisterDataToExport => '没有可导出的寄存器数据';

  @override
  String get addSlaveFirst => '请先添加至少一个从站';

  @override
  String get failedToStartServer => '启动服务端传输失败';

  @override
  String startFailed(String error) {
    return '启动失败: $error';
  }

  @override
  String get searchHint => '搜索十六进制数据或错误信息...';

  @override
  String get pauseLogging => '暂停日志';

  @override
  String get resumeLogging => '恢复日志';

  @override
  String get clearLog => '清除日志';

  @override
  String get hideSearch => '隐藏搜索';

  @override
  String get selectDevice => '选择设备';

  @override
  String get device => '设备';

  @override
  String register(int address) {
    return '寄存器 $address';
  }

  @override
  String get listenAddress => '监听地址';

  @override
  String get listenPort => '监听端口';

  @override
  String get protocol => '协议';

  @override
  String get bleSlaveNotSupported => 'BLE 从站模式不支持';
}
