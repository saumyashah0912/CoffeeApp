import Foundation
import Supabase

// The connection to Supabase. One copy, used by the whole app.
//
// The URL and key are NOT written here. They live in Secrets.swift, which is in .gitignore
// so it never gets pushed to GitHub. Your data is protected by the row level security
// rules in Supabase, not by hiding the key.
let supabase = SupabaseClient(
    supabaseURL: URL(string: Secrets.supabaseURL)!,
    supabaseKey: Secrets.supabaseKey
)
