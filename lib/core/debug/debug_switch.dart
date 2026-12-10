/// Tiny debug switch: arms ONE failure for the next load or the next save.
/// There are no random errors anywhere in the mock API.
class DebugSwitch {
  bool failNextLoad = false;
  bool failNextSave = false;

  bool takeLoadFailure() {
    final armed = failNextLoad;
    failNextLoad = false;
    return armed;
  }

  bool takeSaveFailure() {
    final armed = failNextSave;
    failNextSave = false;
    return armed;
  }
}
