import QtQuick
import QtTest
import "../WifiCredentials.js" as WifiCredentials

TestCase {
    name: "WifiCredentials"

    function test_wpa_psk_rules() {
        verify(!WifiCredentials.validWpaPsk("short"));
        verify(WifiCredentials.validWpaPsk("eight888"));
        verify(WifiCredentials.validWpaPsk("a".repeat(63)));
        verify(!WifiCredentials.validWpaPsk("z".repeat(64)));
        verify(WifiCredentials.validWpaPsk("a1".repeat(32)));
    }

    function test_sae_requires_nonempty_password() {
        verify(!WifiCredentials.validSae(""));
        verify(WifiCredentials.validSae("x"));
    }
}
