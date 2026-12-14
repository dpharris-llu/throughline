export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === '/api/health') {
      if (!env.DB) return Response.json({ok:false,database:'unbound'}, {status:503});
      try {
        const result = await env.DB.prepare('SELECT 1 AS connected').first();
        return Response.json({ok:result?.connected===1,database:'connected'});
      } catch (error) {
        return Response.json({ok:false,database:'error'}, {status:503});
      }
    }
    if (url.pathname.startsWith('/api/')) return Response.json({error:'Not found'}, {status:404});
    return env.ASSETS.fetch(request);
  }
};
