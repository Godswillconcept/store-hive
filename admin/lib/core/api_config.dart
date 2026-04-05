class ApiConfig {
  // Toggle this for local vs tunnel testing
  static const bool useTunnel = true;

  // Replace with your current local IP from `npm run get-ip`
  static const String localIp = "192.168.1.3";
  static const String port = "3021";

  // Replace with your ngrok/localtunnel URL if useTunnel is true
  static const String tunnelUrl = "https://store-hive.loca.lt";

  static String get baseUrl {
    if (useTunnel) {
      return tunnelUrl;
    }
    return "http://$localIp:$port";
  }

  // API Endpoints
  static String get adminBaseUrl => "$baseUrl/api";
}
