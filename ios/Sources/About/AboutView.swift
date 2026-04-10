import SwiftUI

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("dictpaste")
                        .font(.title2.bold())
                    Text(String(localized: "about.description"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("WhisperKit")
                        .font(.headline)
                    Text("Copyright (c) 2023 Argmax, Inc.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(mitLicenseText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            } header: {
                Text(String(localized: "about.licenses.header"))
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Lucide Icons")
                        .font(.headline)
                    Text("Copyright (c) 2026 Lucide Icons and Contributors")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(iscLicenseText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Feather Icons")
                        .font(.headline)
                    Text("Copyright (c) 2013-present Cole Bemis")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(localized: "about.feather.note"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(mitLicenseText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                Link(destination: URL(string: "https://github.com/hwrok/dictpaste-app")!) {
                    Label(String(localized: "about.source-code"), systemImage: "chevron.left.forwardslash.chevron.right")
                }
                Link(destination: URL(string: "https://github.com/argmaxinc/WhisperKit")!) {
                    Label(String(localized: "about.whisperkit-github"), systemImage: "link")
                }
                Link(destination: URL(string: "https://github.com/lucide-icons/lucide")!) {
                    Label(String(localized: "about.lucide-github"), systemImage: "link")
                }
            }
        }
        .navigationTitle(String(localized: "about.title"))
    }

    private var iscLicenseText: String {
        """
        Permission to use, copy, modify, and/or distribute this software for any \
        purpose with or without fee is hereby granted, provided that the above \
        copyright notice and this permission notice appear in all copies.

        THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES \
        WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF \
        MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR \
        ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES \
        WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN \
        ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF \
        OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
        """
    }

    private var mitLicenseText: String {
        """
        Permission is hereby granted, free of charge, to any person obtaining a copy \
        of this software and associated documentation files (the "Software"), to deal \
        in the Software without restriction, including without limitation the rights \
        to use, copy, modify, merge, publish, distribute, sublicense, and/or sell \
        copies of the Software, and to permit persons to whom the Software is \
        furnished to do so, subject to the following conditions:

        The above copyright notice and this permission notice shall be included in all \
        copies or substantial portions of the Software.

        THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR \
        IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, \
        FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE \
        AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER \
        LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, \
        OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE \
        SOFTWARE.
        """
    }
}
