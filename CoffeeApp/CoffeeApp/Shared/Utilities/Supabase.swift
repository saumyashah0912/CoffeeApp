import Foundation
import Supabase

// The connection to Supabase. One copy, used by the whole app.
//
// Fill in the two values below from your Supabase project:
//   Project Settings -> API -> "Project URL" and "anon public" key.
// The anon key is meant to be inside the app. Your data is protected by the
// row level security rules in Supabase/setup.sql, not by hiding this key.
let supabase = SupabaseClient(
    supabaseURL: URL(string: "https://thxtnoshcytxxzukwmmm.supabase.co")!,
    supabaseKey: "sb_publishable_Wheok1b9DwNzcTzJ0SFOeQ_IXdlgqgy"
)
