<?php
// SPDX-FileCopyrightText: 2026 Conduction B.V.
// SPDX-License-Identifier: EUPL-1.2
//
// Links Nextcloud and OpenProject for the snapshot, the way the integration's
// integration_setup.sh does: a Nextcloud file storage in OpenProject, the
// OpenProject OAuth client in Nextcloud, and Nextcloud's OAuth client back
// in OpenProject. Runs in the Nextcloud container while both apps are up.
//
//   php link.php <nextcloud-url> <openproject-url>

[, $nextcloud, $openproject] = $argv;
$admin = 'admin:admin';

function call(string $method, string $url, array $body): array {
	global $admin;
	$curl = curl_init($url);
	curl_setopt_array($curl, [
		CURLOPT_CUSTOMREQUEST => $method,
		CURLOPT_USERPWD => $admin,
		CURLOPT_RETURNTRANSFER => true,
		CURLOPT_HTTPHEADER => ['Content-Type: application/json', 'Accept: application/hal+json', 'X-Requested-With: XMLHttpRequest', 'OCS-APIRequest: true'],
		CURLOPT_POSTFIELDS => json_encode($body),
	]);
	$raw = (string)curl_exec($curl);
	$status = curl_getinfo($curl, CURLINFO_HTTP_CODE);
	$answer = json_decode($raw, true);
	if ($status >= 300 || !is_array($answer)) {
		fwrite(STDERR, "$method $url answered $status: $raw\n");
		exit(1);
	}
	return $answer;
}

$storage = call('POST', "$openproject/api/v3/storages", [
	'name' => 'Nextcloud Zuiddrecht',
	'applicationPassword' => '',
	'_links' => [
		'origin' => ['href' => $nextcloud],
		'type' => ['href' => 'urn:openproject-org:api:v3:storages:Nextcloud'],
	],
]);

$setup = call('POST', "$nextcloud/index.php/apps/integration_openproject/setup", ['values' => [
	'openproject_instance_url' => $openproject,
	'openproject_client_id' => $storage['_embedded']['oauthApplication']['clientId'],
	'openproject_client_secret' => $storage['_embedded']['oauthApplication']['clientSecret'],
	'default_enable_navigation' => true,
	'default_enable_unified_search' => true,
	'setup_project_folder' => false,
	'setup_app_password' => false,
]]);

call('POST', "$openproject/api/v3/storages/{$storage['id']}/oauth_client_credentials", [
	'clientId' => $setup['nextcloud_client_id'],
	'clientSecret' => $setup['nextcloud_client_secret'],
]);

echo "Linked: storage {$storage['id']} in OpenProject, OAuth clients on both sides.\n";
