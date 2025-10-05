// Minimal wrapper around WebLLM for Flutter web interop
// Exposes global functions for initializing and generating text

window.webllmController = {
    engine: null,
    ready: false,
    lastError: null,
};

// Initialize with a default tiny model to validate pipeline
// You can change model here; it must be a WebLLM-supported model name
window.webllmInit = async function(modelName = 'Mistral-7B-Instruct-v0.2-q4f16_1-MLC') {
    try {
        const { CreateWebWorkerMLCEngine } = window.webllm;
        window.webllmController.ready = false;
        window.webllmController.lastError = null;
        // Load engine in a worker with default assets (fetched from CDN)
        const engine = await CreateWebWorkerMLCEngine(
            modelName, {
                // Default chat template is fine for instruct models
            }
        );
        window.webllmController.engine = engine;
        window.webllmController.ready = true;
        return true;
    } catch (e) {
        console.error('webllmInit error', e);
        window.webllmController.lastError = String(e);
        return false;
    }
}

window.webllmGenerate = async function(prompt) {
    try {
        if (!window.webllmController.ready || !window.webllmController.engine) {
            throw new Error('Engine not initialized');
        }
        const engine = window.webllmController.engine;
        const messages = [
            { role: 'system', content: 'You are a helpful assistant.' },
            { role: 'user', content: prompt }
        ];
        const chunks = [];
        const reply = await engine.chat.completions.create({
            messages,
            stream: true,
            temperature: 0.2,
            max_tokens: 256,
        });
        for await (const delta of reply) {
            if (delta ? .choices ? .[0] ? .delta ? .content) {
                chunks.push(delta.choices[0].delta.content);
            }
        }
        return chunks.join('');
    } catch (e) {
        console.error('webllmGenerate error', e);
        return 'Erreur WebLLM: ' + String(e);
    }
}