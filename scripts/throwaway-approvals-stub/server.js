// Throwaway stand-in for das-commitments-stubs with a controllable Approvals CoC verdict.
// Stories tagged "Needs Throwaway Approvals Stub" need this running INSTEAD of das-commitments-stubs (stop that first).
// Run with the stub's folder as cwd (relative cert/response paths):
//   cd C:\code\sfa\das-commitments-stubs && node C:\code\sfa\misc\sfa-earnings-storybook\scripts\throwaway-approvals-stub\server.js
// Every other module is the real stub's, unchanged; our approvals route is registered first so it wins.

const STUB = 'C:/code/sfa/das-commitments-stubs/';
const path = require('path');
const fs = require('fs');
const https = require('https');
const express = require(STUB + 'node_modules/express');
const bodyParser = require(STUB + 'node_modules/body-parser');
const config = require(STUB + 'config');

require(STUB + 'modules/shared/querystring');

const app = express();
app.use(bodyParser.json());
app.set('view engine', 'pug');
app.set('views', path.join(STUB, 'views'));

// ── Control ────────────────────────────────────────────────────────────────
// verdicts: { StartDate?: status, Prices?: status, PlannedEndDate?: status, PendingApprovalsExist?: bool }.
// A missing status key falls back to the default rule; PendingApprovalsExist defaults to false.
let verdicts = {};
const requests = [];

app.put('/_control/verdicts', (req, res) => {
    verdicts = req.body || {};
    console.log(`[throwaway] verdicts set: ${JSON.stringify(verdicts)}`);
    res.json({ verdicts });
});
app.delete('/_control/verdicts', (req, res) => {
    verdicts = {};
    console.log('[throwaway] verdicts reset');
    res.json({ verdicts });
});
app.get('/_control/verdicts', (req, res) => res.json({ verdicts }));
app.get('/_control/requests', (req, res) => res.json(requests));
app.delete('/_control/requests', (req, res) => { requests.length = 0; res.json([]); });

// ── Approvals CoC ask ──────────────────────────────────────────────────────
// Defaults match the real stub: StartDate by day (13th pending, 14th auto-rejected, else auto-approved);
// Prices pending; PlannedEndDate auto-approved. Unlike the real stub, a Prices item is returned whenever NewPrices is sent.
function defaultStartDateStatus(newStartDate) {
    switch (new Date(newStartDate).getUTCDate()) {
        case 13: return 'EmployerApprovalRequested';
        case 14: return 'AutoRejected';
        default: return 'autoApproved';
    }
}

app.put('/commitments-v2-api/approvals/:learningKey', (req, res) => {
    const body = req.body || {};
    requests.push({ at: new Date().toISOString(), learningKey: req.params.learningKey, body });

    const changes = body.Changes || [];
    const newPrices = body.NewPrices || [];
    const result = [];

    const startDate = changes.find(c => c.ChangeType === 'StartDate');
    if (startDate) {
        result.push({
            changeType: 'StartDate',
            approvalStatus: verdicts.StartDate || defaultStartDateStatus(startDate.Data && startDate.Data.New),
            data: { old: startDate.Data && startDate.Data.Old, new: startDate.Data && startDate.Data.New }
        });
    }
    if (newPrices.length > 0) {
        result.push({ changeType: 'Prices', approvalStatus: verdicts.Prices || 'EmployerApprovalRequested', data: null });
    }
    const plannedEndDate = changes.find(c => c.ChangeType === 'PlannedEndDate');
    if (plannedEndDate) {
        result.push({
            changeType: 'PlannedEndDate',
            approvalStatus: verdicts.PlannedEndDate || 'autoApproved',
            data: { old: plannedEndDate.Data && plannedEndDate.Data.Old, new: plannedEndDate.Data && plannedEndDate.Data.New }
        });
    }

    if (result.length === 0) {
        console.log(`[throwaway] approvals ${req.params.learningKey}: nothing supported in ${JSON.stringify(changes.map(c => c.ChangeType))} -> 500`);
        return res.status(500).json({ error: 'Throwaway stub: no StartDate or PlannedEndDate change and no NewPrices' });
    }

    const pendingApprovalsExist = verdicts.PendingApprovalsExist === true;

    console.log(`[throwaway] approvals ${req.params.learningKey}: ${result.map(r => `${r.changeType}=${r.approvalStatus}`).join(', ')}, pendingApprovalsExist=${pendingApprovalsExist}`);
    res.status(201).json({ changes: result, newPrices, pendingApprovalsExist });
});

// ── Everything else: the real stub's modules ───────────────────────────────
app.get('/', (req, res) => res.send('Throwaway approvals stub (das-commitments-stubs modules + controllable CoC verdicts)'));

const modules = [
    'provider-relationships', 'location-api', 'provider-account-api', 'courses-api', 'provider-courses-api',
    'levy-transfer-matching-api', 'learner-data-api', 'accounts-api', 'collection-calendar-api', 'commitments-v2-api',
    'forecasting-api', 'rofjaa-api', 'apim-endpoints/reservations', 'apim-endpoints/approvals',
    'apim-endpoints/manage-apprenticeships', 'reservations-ui', 'reservations-api', 'employer-profiles-api',
    'employer-users-api', 'provider-events-api', 'recruit-api', 'candidate-api', 'training-provider-api',
    'faa-legacy-api', 'apim-endpoints/apprentice-feedback-api', 'apprentice-accounts-api', 'assessor-service-api',
    'collection-calendar-api', 'finance-api', 'courses-types-api', 'sld-data-api'
];
for (const m of modules) require(STUB + 'modules/' + m + '/module')(app);

https.createServer({
    key: fs.readFileSync(STUB + 'certs/localhost+2-key.pem'),
    cert: fs.readFileSync(STUB + 'certs/localhost+2.pem'),
    requestCert: false,
    rejectUnauthorized: false
}, app).listen(config.sslport, () => console.log(`[throwaway] https listening on ${config.sslport}`));

app.listen(config.port, () => console.log(`[throwaway] http listening on ${config.port}`));
