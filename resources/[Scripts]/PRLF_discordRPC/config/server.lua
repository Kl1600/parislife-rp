Config = Config or {}

Config.Webhooks = {
    Disconnect = GetConvar('prlf_webhook_disconnect', ''),
    JobChange = GetConvar('prlf_webhook_jobs', ''),
    Twitter = GetConvar('prlf_webhook_twt', ''),
    Kidnapping = GetConvar('prlf_webhook_kidnapping', ''),
    AtmRobbery = GetConvar('prlf_webhook_atmrobbery', ''),
    LtdRobbery = GetConvar('prlf_webhook_ltdrobbery', ''),
    Gardeavue = GetConvar('prlf_webhook_gardeavue', 'https://discord.com/api/webhooks/1503064804552741045/c1MRaOM-3qdRfiYsw3krhCLM2fk7PNVlHmCcD-2g8c_GmowAZ15DbvHZsHDuukFBONOu')
}
