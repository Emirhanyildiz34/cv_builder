import { serve } from "https://deno.land/std@0.177.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.38.0"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { linkedin_url } = await req.json()

    if (!linkedin_url) {
      return new Response(
        JSON.stringify({ message: "LinkedIn URL eksik." }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
      )
    }

    const rapidApiKey = Deno.env.get('RAPIDAPI_KEY')
    if (!rapidApiKey) {
      return new Response(
        JSON.stringify({ message: "Sunucuda RAPIDAPI_KEY bulunamadı. Lütfen Supabase ayarlarına ekleyin." }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
      )
    }

    // 1. Fetch from RapidAPI (Fresh Linkedin Profile Data endpoint)
    const apiUrl = `https://fresh-linkedin-profile-data.p.rapidapi.com/get-linkedin-profile?linkedin_url=${encodeURIComponent(linkedin_url)}`;
    
    const apiResponse = await fetch(apiUrl, {
      method: 'GET',
      headers: {
        'x-rapidapi-key': rapidApiKey,
        'x-rapidapi-host': 'fresh-linkedin-profile-data.p.rapidapi.com'
      }
    });

    if (!apiResponse.ok) {
      throw new Error(`RapidAPI Hatası: Profili okuyamadı. (Kod: ${apiResponse.status})`);
    }

    const linkedInData = await apiResponse.json();
    const profile = linkedInData.data || {};

    // 2. Parse Data to match CV structure
    const fullName = profile.full_name || profile.name || "İsimsiz";
    const jobTitle = profile.headline || profile.job_title || "";
    const email = profile.email || "";
    const phone = profile.phone || "";
    const summary = profile.summary || profile.about || "";
    
    const experiences = (profile.experiences || []).map((exp: any) => ({
      title: exp.title,
      company: exp.company,
      start_date: exp.start_date,
      end_date: exp.end_date || "Devam ediyor",
      description: exp.description
    }));

    const educations = (profile.educations || []).map((edu: any) => ({
      school: edu.school || edu.institution,
      degree: edu.degree,
      start_date: edu.start_date,
      end_date: edu.end_date
    }));

    const skills = profile.skills || [];

    // 3. Create Supabase client to save to database
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Get current user
    const {
      data: { user },
    } = await supabaseClient.auth.getUser()

    if (!user) {
      throw new Error("Kullanıcı oturumu bulunamadı.");
    }

    // 4. Insert into cvs table
    const { data: cv, error: dbError } = await supabaseClient
      .from('cvs')
      .insert({
        user_id: user.id,
        full_name: fullName,
        job_title: jobTitle,
        email: email,
        phone: phone,
        summary: summary,
        experience: experiences,
        education: educations,
        skills: skills
      })
      .select()
      .single()

    if (dbError) {
      throw new Error(`Veritabanı hatası: ${dbError.message}`);
    }

    // Return success to Flutter
    return new Response(
      JSON.stringify({ status: 'success', data: cv }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
    )

  } catch (error: any) {
    return new Response(
      JSON.stringify({ status: 'error', message: error.message || "Bir hata oluştu." }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 } // Always 200 so Flutter parses it cleanly
    )
  }
})
