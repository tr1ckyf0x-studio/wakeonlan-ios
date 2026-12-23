bootstrap: mise_bootstrap install_bundle generate_xcodeproj_file

# .bin holds links for the callers that cannot count on PATH: the SwiftLint build phase and fastlane.
# xcodegen has no link on purpose. Through a symlink it cannot find its SettingPresets, and it drops
# those build settings from the project while still exiting with 0.
mise_bootstrap:
	mise install --locked
	mkdir -p .bin
	ln -sf "$$(mise which swiftlint)" .bin/swiftlint
	ln -sf "$$(mise which xcbeautify)" .bin/xcbeautify

install_bundle:
	bundle install

generate_xcodeproj_file:
	mise exec -- xcodegen

check_strings:
	python3 Scripts/find_unused_strings.py
	python3 Scripts/normalise_string_catalogues.py --check

normalise_strings:
	python3 Scripts/normalise_string_catalogues.py

git_clean:
	git clean -f -d -x

sync_development_certificates:
	bundle exec fastlane ios sync_development_certificates
