// Minimal Node-RED settings for the fire pump project.
// node-red/start-local.example.bat copies this file into Node-RED's data folder.
// With your own Node-RED, copy the lines you need into your own settings.js.
module.exports = {
    uiPort: process.env.PORT || 1880,
    flowFile: 'flows.json',

    // Encrypts flows_cred.json (SMTP user/password). Set it in start-local.bat - never commit it.
    credentialSecret: process.env.NODE_RED_CREDENTIAL_SECRET,

    // REQUIRED: the "Make PDF" function node uses the pdfkit module
    functionExternalModules: true,
    functionTimeout: 0,

    logging: {
        console: { level: 'info', metrics: false, audit: false }
    },
    editorTheme: { projects: { enabled: false } }

    // The editor has no login. Run it on your own computer only, or enable adminAuth
    // before exposing it on a network:
    // https://nodered.org/docs/user-guide/runtime/securing-node-red
};
