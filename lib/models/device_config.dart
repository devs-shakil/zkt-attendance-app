class DeviceConfig {
  final String id;
  final String name;
  final String ip;
  final int port;
  final String serialNumber;
  final int timeout;

  const DeviceConfig({
    this.id = 'default',
    this.name = 'ZKTeco K50-A',
    this.ip = '192.168.68.201',
    this.port = 4370,
    this.serialNumber = '',
    this.timeout = 10000,
  });

  DeviceConfig copyWith({
    String? id,
    String? name,
    String? ip,
    int? port,
    String? serialNumber,
    int? timeout,
  }) {
    return DeviceConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      ip: ip ?? this.ip,
      port: port ?? this.port,
      serialNumber: serialNumber ?? this.serialNumber,
      timeout: timeout ?? this.timeout,
    );
  }
}
