import { getStatistiques } from '../modules/admin/admin.service'

;(async () => {
  try {
    const result = await getStatistiques(30)
    console.log('✓ getStatistiques OK:', JSON.stringify(result).slice(0, 200))
  } catch(e: unknown) {
    const err = e instanceof Error ? e : new Error(String(e))
    console.log('✗ getStatistiques FAILED:', err.message)
    console.log('Stack:', err.stack?.split('\n').slice(0,5).join('\n'))
  }
  process.exit(0)
})()
