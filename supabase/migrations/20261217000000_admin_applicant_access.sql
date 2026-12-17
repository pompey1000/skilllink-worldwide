create function public.skilllink_admin_applicants()
returns setof jsonb language sql stable security definer set search_path = ''
as $$
 select jsonb_build_object(
   'id',a.id,'opening_id',a.opening_id,'full_name',a.full_name,
   'email',a.email,'phone',a.phone,'city',a.city,'experience',a.experience,
   'availability',a.availability,'message',a.message,'review_status',a.review_status,
   'created_at',a.created_at,'company_name',b.company_name,'title',j.title
 )
 from public.company_worker_applications a
 join public.company_job_openings j on j.id=a.opening_id and j.company_id=a.company_id
 join public.business_accounts b on b.user_id=a.company_id
 where (select auth.uid()) is not null and (select public.is_skilllink_admin()) is true
 order by a.created_at desc, a.id
$$;
revoke all on function public.skilllink_admin_applicants() from public,anon;
grant execute on function public.skilllink_admin_applicants() to authenticated;

create function public.skilllink_admin_set_stage(p_application_id uuid,p_status text,p_previous text)
returns boolean language plpgsql security definer set search_path = ''
as $$
begin
 if auth.uid() is null or public.is_skilllink_admin() is not true then
   raise exception 'Administrator access required' using errcode='42501';
 end if;
 if p_status is null or p_status not in ('new','under_review','interview','hired','not_selected') then
   raise exception 'Unknown hiring stage';
 end if;
 update public.company_worker_applications
 set review_status=p_status
 where id=p_application_id and review_status=p_previous;
 return found;
end;
$$;
revoke all on function public.skilllink_admin_set_stage(uuid,text,text) from public,anon;
grant execute on function public.skilllink_admin_set_stage(uuid,text,text) to authenticated;
