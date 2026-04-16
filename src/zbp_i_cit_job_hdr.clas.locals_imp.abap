"=============================================================================
" LOCAL HANDLER: JOB HEADER
"=============================================================================
CLASS lhc_JobHeader DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    CLASS-DATA: mt_job_buffer  TYPE TABLE OF zcit_job_hdr  WITH DEFAULT KEY,
                mt_cand_buffer TYPE TABLE OF zcit_cand_det WITH DEFAULT KEY.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR JobHeader RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR JobHeader RESULT result.
    METHODS create  FOR MODIFY IMPORTING entities FOR CREATE JobHeader.
    METHODS update  FOR MODIFY IMPORTING entities FOR UPDATE JobHeader.
    METHODS delete  FOR MODIFY IMPORTING keys    FOR DELETE JobHeader.
    METHODS read    FOR READ   IMPORTING keys    FOR READ   JobHeader RESULT result.
    METHODS lock    FOR LOCK   IMPORTING keys    FOR LOCK   JobHeader.
    METHODS cba_Candidate FOR MODIFY
      IMPORTING entities_cba FOR CREATE JobHeader\_Candidate.
    METHODS rba_Candidate FOR READ
      IMPORTING keys_rba FOR READ JobHeader\_Candidate
                FULL result_requested
      RESULT result LINK association_links.
    METHODS closeJob FOR MODIFY
      IMPORTING keys FOR ACTION JobHeader~closeJob RESULT result.
    METHODS openJob  FOR MODIFY
      IMPORTING keys FOR ACTION JobHeader~openJob  RESULT result.
ENDCLASS.

CLASS lhc_JobHeader IMPLEMENTATION.

  METHOD get_global_authorizations.
    result = VALUE #( %create = if_abap_behv=>auth-allowed ).
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF ZI_CIT_JOB_HDR IN LOCAL MODE
      ENTITY JobHeader FIELDS ( JobStatus )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_jobs).
    result = VALUE #(
      FOR ls IN lt_jobs (
        %tky             = ls-%tky
        %action-closeJob = COND #( WHEN ls-JobStatus = 'Open'
                           THEN if_abap_behv=>fc-o-enabled
                           ELSE if_abap_behv=>fc-o-disabled )
        %action-openJob  = COND #( WHEN ls-JobStatus = 'Closed'
                           THEN if_abap_behv=>fc-o-enabled
                           ELSE if_abap_behv=>fc-o-disabled )
      )
    ).
  ENDMETHOD.

  METHOD create.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      DATA(ls_job) = CORRESPONDING zcit_job_hdr( <ls_entity> MAPPING FROM ENTITY ).
      ls_job-job_status = 'Open'.
      CLEAR ls_job-job_uuid.

      DATA lv_counter TYPE i VALUE 1.
      DATA lv_found   TYPE abap_bool VALUE abap_false.
      DATA lv_test_id TYPE c LENGTH 20.

      WHILE lv_found = abap_false.
        lv_test_id = |JOB-{ lv_counter WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.

        SELECT SINGLE @abap_true FROM zcit_job_hdr
          WHERE job_id = @lv_test_id
          INTO @DATA(lv_exists_active).

        SELECT SINGLE @abap_true FROM zcit_job_hdr_d
          WHERE jobid = @lv_test_id
          INTO @DATA(lv_exists_draft).

        DATA(lv_exists_buffer) = abap_false.
        READ TABLE mt_job_buffer WITH KEY job_id = lv_test_id
          TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          lv_exists_buffer = abap_true.
        ENDIF.

        IF lv_exists_active  = abap_true OR
           lv_exists_draft   = abap_true OR
           lv_exists_buffer  = abap_true.
          lv_counter = lv_counter + 1.
        ELSE.
          lv_found = abap_true.
        ENDIF.
      ENDWHILE.

      ls_job-job_id = lv_test_id.
      INSERT ls_job INTO TABLE mt_job_buffer.
      APPEND VALUE #( %cid = <ls_entity>-%cid ) TO mapped-jobheader.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      READ TABLE mt_job_buffer
        WITH KEY job_uuid = <ls_entity>-JobUuid
        ASSIGNING FIELD-SYMBOL(<ls_buf>).
      IF sy-subrc <> 0. CONTINUE. ENDIF.
      IF <ls_entity>-%control-JobTitle   = if_abap_behv=>mk-on.
        <ls_buf>-job_title   = <ls_entity>-JobTitle.   ENDIF.
      IF <ls_entity>-%control-Department = if_abap_behv=>mk-on.
        <ls_buf>-department  = <ls_entity>-Department. ENDIF.
      IF <ls_entity>-%control-Location   = if_abap_behv=>mk-on.
        <ls_buf>-location    = <ls_entity>-Location.   ENDIF.
      IF <ls_entity>-%control-JobStatus  = if_abap_behv=>mk-on.
        <ls_buf>-job_status  = <ls_entity>-JobStatus.  ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_del_job) = <ls_key>-JobUuid.
      DELETE FROM zcit_job_hdr  WHERE job_uuid        = @lv_del_job.
      DELETE FROM zcit_cand_det WHERE parent_job_uuid = @lv_del_job.
      DELETE mt_job_buffer  WHERE job_uuid        = <ls_key>-JobUuid.
      DELETE mt_cand_buffer WHERE parent_job_uuid = <ls_key>-JobUuid.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    CHECK keys IS NOT INITIAL.
    SELECT job_uuid, job_id, job_title, department, location, job_status,
           local_created_by, local_created_at, local_last_changed_by,
           local_last_changed_at, last_changed_at
      FROM zcit_job_hdr
      FOR ALL ENTRIES IN @keys
      WHERE job_uuid = @keys-JobUuid
      INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD cba_Candidate.
    LOOP AT entities_cba ASSIGNING FIELD-SYMBOL(<ls_cba>).
      LOOP AT <ls_cba>-%target ASSIGNING FIELD-SYMBOL(<ls_cand_entity>).
        DATA(ls_cand) = CORRESPONDING zcit_cand_det( <ls_cand_entity> MAPPING FROM ENTITY ).
        ls_cand-parent_job_uuid = <ls_cba>-JobUuid.
        CLEAR ls_cand-candidate_uuid.
        INSERT ls_cand INTO TABLE mt_cand_buffer.
        APPEND VALUE #( %cid = <ls_cand_entity>-%cid ) TO mapped-candidate.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_Candidate.
    CHECK keys_rba IS NOT INITIAL.
    SELECT candidate_uuid, parent_job_uuid, candidate_status,
           first_name, last_name, college_name, degree_course,
           cgpa, experience_years,
           resume_mimetype, resume_filename,
           marksheet_mimetype, marksheet_filename,
           photo_mimetype, photo_filename,
           sig_mimetype, sig_filename,
           local_last_changed_by, local_last_changed_at
      FROM zcit_cand_det
      FOR ALL ENTRIES IN @keys_rba
      WHERE parent_job_uuid = @keys_rba-JobUuid
      INTO TABLE @DATA(lt_candidates).

    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<ls_key>).
      LOOP AT lt_candidates ASSIGNING FIELD-SYMBOL(<ls_cand>)
        WHERE parent_job_uuid = <ls_key>-JobUuid.
        IF result_requested = abap_true.
          DATA ls_result LIKE LINE OF result.
          ls_result-CandidateUuid      = <ls_cand>-candidate_uuid.
          ls_result-ParentJobUuid      = <ls_cand>-parent_job_uuid.
          ls_result-CandidateStatus    = <ls_cand>-candidate_status.
          ls_result-FirstName          = <ls_cand>-first_name.
          ls_result-LastName           = <ls_cand>-last_name.
          ls_result-CollegeName        = <ls_cand>-college_name.
          ls_result-DegreeCourse       = <ls_cand>-degree_course.
          ls_result-Cgpa               = <ls_cand>-cgpa.
          ls_result-ExperienceYears    = <ls_cand>-experience_years.
          ls_result-ResumeMimeType     = <ls_cand>-resume_mimetype.
          ls_result-ResumeFileName     = <ls_cand>-resume_filename.
          ls_result-MarkSheetMimeType  = <ls_cand>-marksheet_mimetype.
          ls_result-MarkSheetFileName  = <ls_cand>-marksheet_filename.
          ls_result-PhotoMimeType      = <ls_cand>-photo_mimetype.
          ls_result-PhotoFileName      = <ls_cand>-photo_filename.
          ls_result-SigMimeType        = <ls_cand>-sig_mimetype.
          ls_result-SigFileName        = <ls_cand>-sig_filename.
          ls_result-LocalLastChangedBy = <ls_cand>-local_last_changed_by.
          ls_result-LocalLastChangedAt = <ls_cand>-local_last_changed_at.
          APPEND ls_result TO result.
        ENDIF.
        APPEND VALUE #(
          source-%tky = <ls_key>-%tky
          target-%tky = VALUE #( CandidateUuid = <ls_cand>-candidate_uuid )
        ) TO association_links.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD closeJob.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_uuid) = <ls_key>-JobUuid.
      UPDATE zcit_job_hdr
        SET job_status = 'Closed'
        WHERE job_uuid = @lv_uuid.
      UPDATE zcit_job_hdr_d
        SET jobstatus = 'Closed'
        WHERE jobuuid = @lv_uuid.
    ENDLOOP.
    result = VALUE #(
      FOR key IN keys ( %tky = key-%tky %param = CORRESPONDING #( key ) )
    ).
  ENDMETHOD.

  METHOD openJob.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_uuid) = <ls_key>-JobUuid.
      UPDATE zcit_job_hdr
        SET job_status = 'Open'
        WHERE job_uuid = @lv_uuid.
      UPDATE zcit_job_hdr_d
        SET jobstatus = 'Open'
        WHERE jobuuid = @lv_uuid.
    ENDLOOP.
    result = VALUE #(
      FOR key IN keys ( %tky = key-%tky %param = CORRESPONDING #( key ) )
    ).
  ENDMETHOD.

ENDCLASS.


"=============================================================================
" LOCAL HANDLER: CANDIDATE
"=============================================================================
CLASS lhc_Candidate DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Candidate RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Candidate RESULT result.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Candidate.
    METHODS delete FOR MODIFY IMPORTING keys    FOR DELETE Candidate.
    METHODS read   FOR READ   IMPORTING keys    FOR READ   Candidate RESULT result.
    METHODS rba_Job FOR READ
      IMPORTING keys_rba FOR READ Candidate\_Job
                FULL result_requested
      RESULT result LINK association_links.
    METHODS markSelected FOR MODIFY
      IMPORTING keys FOR ACTION Candidate~markSelected RESULT result.
    METHODS markRejected FOR MODIFY
      IMPORTING keys FOR ACTION Candidate~markRejected RESULT result.
    METHODS markWaiting  FOR MODIFY
      IMPORTING keys FOR ACTION Candidate~markWaiting  RESULT result.
ENDCLASS.

CLASS lhc_Candidate IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF ZI_CIT_JOB_HDR IN LOCAL MODE
      ENTITY Candidate FIELDS ( CandidateStatus )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_cands).
    result = VALUE #(
      FOR ls IN lt_cands (
        %tky = ls-%tky
        %action-markSelected = COND #( WHEN ls-CandidateStatus = 'Selected'
                               THEN if_abap_behv=>fc-o-disabled
                               ELSE if_abap_behv=>fc-o-enabled )
        %action-markRejected = COND #( WHEN ls-CandidateStatus = 'Rejected'
                               THEN if_abap_behv=>fc-o-disabled
                               ELSE if_abap_behv=>fc-o-enabled )
        %action-markWaiting  = COND #( WHEN ls-CandidateStatus = 'Waiting'
                               THEN if_abap_behv=>fc-o-disabled
                               ELSE if_abap_behv=>fc-o-enabled )
      )
    ).
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      READ TABLE lhc_JobHeader=>mt_cand_buffer
        WITH KEY candidate_uuid = <ls_entity>-CandidateUuid
        ASSIGNING FIELD-SYMBOL(<ls_buf>).
      IF sy-subrc <> 0. CONTINUE. ENDIF.
      IF <ls_entity>-%control-CandidateStatus  = if_abap_behv=>mk-on.
        <ls_buf>-candidate_status  = <ls_entity>-CandidateStatus.  ENDIF.
      IF <ls_entity>-%control-FirstName        = if_abap_behv=>mk-on.
        <ls_buf>-first_name        = <ls_entity>-FirstName.        ENDIF.
      IF <ls_entity>-%control-LastName         = if_abap_behv=>mk-on.
        <ls_buf>-last_name         = <ls_entity>-LastName.         ENDIF.
      IF <ls_entity>-%control-CollegeName      = if_abap_behv=>mk-on.
        <ls_buf>-college_name      = <ls_entity>-CollegeName.      ENDIF.
      IF <ls_entity>-%control-DegreeCourse     = if_abap_behv=>mk-on.
        <ls_buf>-degree_course     = <ls_entity>-DegreeCourse.     ENDIF.
      IF <ls_entity>-%control-Cgpa             = if_abap_behv=>mk-on.
        <ls_buf>-cgpa              = <ls_entity>-Cgpa.             ENDIF.
      IF <ls_entity>-%control-ExperienceYears  = if_abap_behv=>mk-on.
        <ls_buf>-experience_years  = <ls_entity>-ExperienceYears.  ENDIF.
      IF <ls_entity>-%control-ResumeContent    = if_abap_behv=>mk-on.
        <ls_buf>-resume_content    = <ls_entity>-ResumeContent.    ENDIF.
      IF <ls_entity>-%control-ResumeMimeType   = if_abap_behv=>mk-on.
        <ls_buf>-resume_mimetype   = <ls_entity>-ResumeMimeType.   ENDIF.
      IF <ls_entity>-%control-ResumeFileName   = if_abap_behv=>mk-on.
        <ls_buf>-resume_filename   = <ls_entity>-ResumeFileName.   ENDIF.
      IF <ls_entity>-%control-MarkSheetContent  = if_abap_behv=>mk-on.
        <ls_buf>-marksheet_content  = <ls_entity>-MarkSheetContent.  ENDIF.
      IF <ls_entity>-%control-MarkSheetMimeType = if_abap_behv=>mk-on.
        <ls_buf>-marksheet_mimetype = <ls_entity>-MarkSheetMimeType. ENDIF.
      IF <ls_entity>-%control-MarkSheetFileName = if_abap_behv=>mk-on.
        <ls_buf>-marksheet_filename = <ls_entity>-MarkSheetFileName. ENDIF.
      IF <ls_entity>-%control-PhotoContent     = if_abap_behv=>mk-on.
        <ls_buf>-photo_content     = <ls_entity>-PhotoContent.     ENDIF.
      IF <ls_entity>-%control-PhotoMimeType    = if_abap_behv=>mk-on.
        <ls_buf>-photo_mimetype    = <ls_entity>-PhotoMimeType.    ENDIF.
      IF <ls_entity>-%control-PhotoFileName    = if_abap_behv=>mk-on.
        <ls_buf>-photo_filename    = <ls_entity>-PhotoFileName.    ENDIF.
      IF <ls_entity>-%control-SignatureContent = if_abap_behv=>mk-on.
        <ls_buf>-signature_content = <ls_entity>-SignatureContent. ENDIF.
      IF <ls_entity>-%control-SigMimeType      = if_abap_behv=>mk-on.
        <ls_buf>-sig_mimetype      = <ls_entity>-SigMimeType.      ENDIF.
      IF <ls_entity>-%control-SigFileName      = if_abap_behv=>mk-on.
        <ls_buf>-sig_filename      = <ls_entity>-SigFileName.      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_del_cand) = <ls_key>-CandidateUuid.
      DELETE FROM zcit_cand_det WHERE candidate_uuid = @lv_del_cand.
      DELETE lhc_JobHeader=>mt_cand_buffer
        WHERE candidate_uuid = <ls_key>-CandidateUuid.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    CHECK keys IS NOT INITIAL.
    SELECT candidate_uuid, parent_job_uuid, candidate_status,
           first_name, last_name, college_name, degree_course,
           cgpa, experience_years,
           resume_mimetype, resume_filename,
           marksheet_mimetype, marksheet_filename,
           photo_mimetype, photo_filename,
           sig_mimetype, sig_filename,
           local_last_changed_by, local_last_changed_at
      FROM zcit_cand_det
      FOR ALL ENTRIES IN @keys
      WHERE candidate_uuid = @keys-CandidateUuid
      INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.

  METHOD rba_Job.
    CHECK keys_rba IS NOT INITIAL.
    DATA lt_parent TYPE TABLE OF sysuuid_x16 WITH DEFAULT KEY.
    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<ls_rba>).
      READ TABLE lhc_JobHeader=>mt_cand_buffer
        WITH KEY candidate_uuid = <ls_rba>-CandidateUuid
        INTO DATA(ls_buf).
      IF sy-subrc = 0.
        APPEND ls_buf-parent_job_uuid TO lt_parent.
      ELSE.
        DATA(lv_rba_uuid) = <ls_rba>-CandidateUuid.
        SELECT SINGLE parent_job_uuid FROM zcit_cand_det
          WHERE candidate_uuid = @lv_rba_uuid
          INTO @DATA(lv_par).
        IF sy-subrc = 0. APPEND lv_par TO lt_parent. ENDIF.
      ENDIF.
    ENDLOOP.
    SORT lt_parent.
    DELETE ADJACENT DUPLICATES FROM lt_parent.
    CHECK lt_parent IS NOT INITIAL.

    DATA lt_jobs TYPE TABLE OF zcit_job_hdr WITH DEFAULT KEY.
    SELECT job_uuid, job_id, job_title, department, location, job_status,
           local_created_by, local_created_at, local_last_changed_by,
           local_last_changed_at, last_changed_at
      FROM zcit_job_hdr
      FOR ALL ENTRIES IN @lt_parent
      WHERE job_uuid = @lt_parent-table_line
      INTO CORRESPONDING FIELDS OF TABLE @lt_jobs.

    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<ls_key_rba>).
      DATA lv_par_uuid TYPE sysuuid_x16.
      READ TABLE lhc_JobHeader=>mt_cand_buffer
        WITH KEY candidate_uuid = <ls_key_rba>-CandidateUuid
        INTO DATA(ls_cb).
      IF sy-subrc = 0.
        lv_par_uuid = ls_cb-parent_job_uuid.
      ELSE.
        DATA(lv_rba2_uuid) = <ls_key_rba>-CandidateUuid.
        SELECT SINGLE parent_job_uuid FROM zcit_cand_det
          WHERE candidate_uuid = @lv_rba2_uuid
          INTO @lv_par_uuid.
      ENDIF.
      READ TABLE lt_jobs WITH KEY job_uuid = lv_par_uuid
        INTO DATA(ls_job).
      IF sy-subrc = 0.
        IF result_requested = abap_true.
          DATA ls_res LIKE LINE OF result.
          ls_res-JobUuid            = ls_job-job_uuid.
          ls_res-JobId              = ls_job-job_id.
          ls_res-JobTitle           = ls_job-job_title.
          ls_res-Department         = ls_job-department.
          ls_res-Location           = ls_job-location.
          ls_res-JobStatus          = ls_job-job_status.
          ls_res-LocalCreatedBy     = ls_job-local_created_by.
          ls_res-LocalCreatedAt     = ls_job-local_created_at.
          ls_res-LocalLastChangedBy = ls_job-local_last_changed_by.
          ls_res-LocalLastChangedAt = ls_job-local_last_changed_at.
          ls_res-LastChangedAt      = ls_job-last_changed_at.
          APPEND ls_res TO result.
        ENDIF.
        APPEND VALUE #(
          source-%tky = <ls_key_rba>-%tky
          target-%tky = VALUE #( JobUuid = ls_job-job_uuid )
        ) TO association_links.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD markSelected.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_uuid) = <ls_key>-CandidateUuid.
      UPDATE zcit_cand_det
        SET candidate_status = 'Selected'
        WHERE candidate_uuid = @lv_uuid.
      UPDATE zcit_cand_det_d
        SET candidatestatus = 'Selected'
        WHERE candidateuuid = @lv_uuid.
    ENDLOOP.
    result = VALUE #(
      FOR key IN keys ( %tky = key-%tky %param = CORRESPONDING #( key ) )
    ).
  ENDMETHOD.

  METHOD markRejected.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_uuid) = <ls_key>-CandidateUuid.
      UPDATE zcit_cand_det
        SET candidate_status = 'Rejected'
        WHERE candidate_uuid = @lv_uuid.
      UPDATE zcit_cand_det_d
        SET candidatestatus = 'Rejected'
        WHERE candidateuuid = @lv_uuid.
    ENDLOOP.
    result = VALUE #(
      FOR key IN keys ( %tky = key-%tky %param = CORRESPONDING #( key ) )
    ).
  ENDMETHOD.

  METHOD markWaiting.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
      DATA(lv_uuid) = <ls_key>-CandidateUuid.
      UPDATE zcit_cand_det
        SET candidate_status = 'Waiting'
        WHERE candidate_uuid = @lv_uuid.
      UPDATE zcit_cand_det_d
        SET candidatestatus = 'Waiting'
        WHERE candidateuuid = @lv_uuid.
    ENDLOOP.
    result = VALUE #(
      FOR key IN keys ( %tky = key-%tky %param = CORRESPONDING #( key ) )
    ).
  ENDMETHOD.

ENDCLASS.


"=============================================================================
" SAVER CLASS
"=============================================================================
CLASS lsc_ZI_CIT_JOB_HDR DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS adjust_numbers REDEFINITION.
    METHODS save           REDEFINITION.
    METHODS cleanup        REDEFINITION.
ENDCLASS.

CLASS lsc_ZI_CIT_JOB_HDR IMPLEMENTATION.

  METHOD adjust_numbers.
    LOOP AT mapped-jobheader ASSIGNING FIELD-SYMBOL(<ls_job>)
      WHERE JobUuid IS INITIAL.
      TRY.
          DATA(lv_job_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error. CONTINUE.
      ENDTRY.
      <ls_job>-JobUuid = lv_job_uuid.
      DATA(lv_idx) = sy-tabix.
      READ TABLE lhc_JobHeader=>mt_job_buffer
        INDEX lv_idx ASSIGNING FIELD-SYMBOL(<ls_jb>).
      IF sy-subrc = 0.
        <ls_jb>-job_uuid = lv_job_uuid.
      ENDIF.
    ENDLOOP.

    LOOP AT mapped-candidate ASSIGNING FIELD-SYMBOL(<ls_cand>)
      WHERE CandidateUuid IS INITIAL.
      TRY.
          DATA(lv_cand_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error. CONTINUE.
      ENDTRY.
      <ls_cand>-CandidateUuid = lv_cand_uuid.
      DATA(lv_cidx) = sy-tabix.
      READ TABLE lhc_JobHeader=>mt_cand_buffer
        INDEX lv_cidx ASSIGNING FIELD-SYMBOL(<ls_cb>).
      IF sy-subrc = 0.
        <ls_cb>-candidate_uuid = lv_cand_uuid.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD save.
    IF lhc_JobHeader=>mt_job_buffer IS NOT INITIAL.
      MODIFY zcit_job_hdr FROM TABLE @lhc_JobHeader=>mt_job_buffer.
    ENDIF.
    IF lhc_JobHeader=>mt_cand_buffer IS NOT INITIAL.
      MODIFY zcit_cand_det FROM TABLE @lhc_JobHeader=>mt_cand_buffer.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    CLEAR: lhc_JobHeader=>mt_job_buffer,
           lhc_JobHeader=>mt_cand_buffer.
  ENDMETHOD.

ENDCLASS.
