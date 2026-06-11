import { NextResponse, type NextRequest } from 'next/server'

const PUBLIC_ROUTES = ['/login', '/test-firebase']

// Proxy runs in Edge Runtime — Firebase Admin SDK is not available here.
// We do a lightweight cookie-presence check only. Full token verification
// happens in server components via getCurrentUser() → adminAuth().verifySessionCookie().
export default async function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl
  const isPublicRoute = PUBLIC_ROUTES.some(route => pathname.startsWith(route))
  const hasSession = request.cookies.has('__session')

  if (!hasSession && !isPublicRoute) {
    const url = request.nextUrl.clone()
    url.pathname = '/login'
    return NextResponse.redirect(url)
  }

  // Do NOT redirect /login → /dashboard here.
  // The login page itself checks session validity via verifySessionCookie().
  // Redirecting here causes ERR_TOO_MANY_REDIRECTS when the cookie is
  // present but invalid (middleware has no way to verify it in Edge Runtime).

  return NextResponse.next()
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico|api/auth|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)'],
}
