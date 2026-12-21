// Minimal Node-RED settings for the fire pump project.
// For a manual (non-Docker) install, copy the lines you need into your own settings.js.
module.exports = {
    uiPort: process.env.PORT || 1880,
    flowFile: 'flows.json',

    // Encrypts flows_cred.json (SMTP user/password). Set it in .env - never commit it.
    credentialSecret: process.env.NODE_RED_CREDENTIAL_SECRET,

    // REQUIRED: the "Make PDF" function node uses the pdfkit module
    functionExternalModules: true,
    functionTimeout: 0,

    logging: {
        console: { level: 'info', metrics: false, audit: false }
    },
    editorTheme: { projects: { enabled: false } }

    // The editor is only published on 127.0.0.1 by docker-compose.
    // Before exposing it on a network, enable adminAuth:
    // https://nodered.org/docs/user-guide/runtime/securing-node-red
};
