<?php
// SPDX-FileCopyrightText: 2026 Conduction B.V.
// SPDX-License-Identifier: EUPL-1.2
//
// Hands dossiq's demo cases to the Zuiddrecht team: the seed gives every case
// to admin, and a case is readable by its assignee. Permit cases go to the
// permits team, the rest to the colleague named per case type.
//
//   php assign-cases.php <nextcloud-url>

[, $nextcloud] = $argv;

const OWNERS = [
	'omgevingsvergunning' => ['pieter', 'sanne', 'pieter', 'marieke'],
	'klacht-behandeling' => ['thomas'],
	'melding-openbare-ruimte' => ['yasmina'],
	'subsidieaanvraag' => ['hanneke'],
];

function call(string $method, string $url, ?array $body = null): array {
	$curl = curl_init($url);
	curl_setopt_array($curl, [
		CURLOPT_CUSTOMREQUEST => $method,
		CURLOPT_USERPWD => 'admin:admin',
		CURLOPT_RETURNTRANSFER => true,
		CURLOPT_HTTPHEADER => ['Content-Type: application/json', 'OCS-APIRequest: true'],
		CURLOPT_POSTFIELDS => $body === null ? null : json_encode($body),
	]);
	$raw = (string)curl_exec($curl);
	$status = curl_getinfo($curl, CURLINFO_HTTP_CODE);
	$answer = json_decode($raw, true);
	if ($status >= 300 || !is_array($answer)) {
		fwrite(STDERR, "$method $url answered $status: " . substr($raw, 0, 500) . "\n");
		exit(1);
	}
	return $answer;
}

$base = "$nextcloud/index.php/apps/openregister/api/objects/dossiq/case";
$turn = [];
$assigned = [];
foreach (call('GET', "$base?_limit=200")['results'] as $case) {
	$owners = OWNERS[$case['caseTypeIdentifier'] ?? ''] ?? null;
	if ($owners === null || ($case['assignee'] ?? '') !== 'admin') {
		continue;
	}
	$type = $case['caseTypeIdentifier'];
	$owner = $owners[($turn[$type] = ($turn[$type] ?? -1) + 1) % count($owners)];
	call('PATCH', "$base/{$case['id']}", ['assignee' => $owner]);
	$assigned[$owner] = ($assigned[$owner] ?? 0) + 1;
}

ksort($assigned);
echo 'Cases assigned: ' . implode(', ', array_map(fn ($user, $count) => "$user $count", array_keys($assigned), $assigned)) . ".\n";
