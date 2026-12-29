{ ... }:

{
  # Suspend first, then hibernate to swap after a while to save battery.
  # Requires swap that is at least as large as the RAM and is available in the initrd.
  services.logind.settings.Login.SleepOperation = "suspend-then-hibernate";
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30min";
    HibernateOnACPower = false; # just stay suspended while charging
  };
}
