class ApiConfig {
  // Toggle this for local vs tunnel testing
  static const bool useTunnel = false;

  // Replace with your current local IP from `npm run get-ip` in server folder
  static const String localIp = "192.168.1.8";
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
  static String get clientBaseUrl => "$baseUrl/api";
}
