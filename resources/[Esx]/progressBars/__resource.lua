shared_script '@WaveShield/resource/include.lua'

resource_manifest_version '77731fab-63ca-442c-a67b-abc70f28dfa5'
lua54 'yes'
ui_page 'h.html'

client_scripts {
    'client.lua'
} 

files {
    'h.html'
}

export "startUI"

dependency '/assetpacks'