import './globals.css';
import type { Metadata } from 'next';
export const metadata: Metadata = { title: 'Meet Maliel', description: 'Schedule a conversation with Maliel.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
