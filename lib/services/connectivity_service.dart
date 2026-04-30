import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  Future<bool> isConnected() async {

    final ConnectivityResult result = await Connectivity().checkConnectivity();

    return result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet;
  }

  // Stream qui retourne ConnectivityResult (singulier)
  Stream<ConnectivityResult> get connectivityStream =>
      Connectivity().onConnectivityChanged;
}
