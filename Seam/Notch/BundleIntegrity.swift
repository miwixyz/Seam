import Foundation
import Security

/// E17a: /usr/bin/perl prüft keine Signatur. Bevor Seam den Adapter startet, muss das
/// eigene Bundle unverändert sein – Ressourcen (Perl-Skript) und eingebetteter Code
/// (Framework, Test-Programm) sind von der Signatur versiegelt.
enum BundleIntegrity {
    static func isIntact(_ bundleURL: URL) -> Bool {
        var code: SecStaticCode?
        guard SecStaticCodeCreateWithPath(bundleURL as CFURL, [], &code) == errSecSuccess, let code else { return false }
        let flags = SecCSFlags(rawValue: kSecCSCheckNestedCode | kSecCSStrictValidate | kSecCSCheckAllArchitectures)
        return SecStaticCodeCheckValidity(code, flags, nil) == errSecSuccess
    }
}
