bootstrap: mint_bootstrap install_bundle generate_xcodeproj_file

mint_bootstrap:
	MINT_LINK_PATH=.bin mint bootstrap --link

install_bundle:
	bundle install

generate_xcodeproj_file:
	mint run xcodegen

check_strings:
	python3 Scripts/find_unused_strings.py
	python3 Scripts/normalise_string_catalogues.py --check

normalise_strings:
	python3 Scripts/normalise_string_catalogues.py

git_clean:
	git clean -f -d -x

sync_development_certificates:
	bundle exec fastlane ios sync_development_certificates
