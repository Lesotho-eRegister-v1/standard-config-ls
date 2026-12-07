SELECT
    CAST('#startDate#' AS DATE) AS "Date of data collection",

    COALESCE(parent_loc.name, loc.name) AS "Facility name",

    MONTHNAME(c.art_start) AS "Cohort month",

    YEAR(c.art_start) AS "Cohort year",

    c.art_start AS "Art start date",

    (
        SELECT pi.identifier
        FROM patient_identifier pi
        WHERE pi.patient_id = c.person_id AND pi.identifier_type = 5 AND pi.voided = 0
        ORDER BY pi.preferred DESC, pi.date_created DESC
        LIMIT 1
    ) AS "Unique ART Number",

    (
        SELECT TRIM(CONCAT_WS(' ', pn.given_name, pn.middle_name, pn.family_name))
        FROM person_name pn
        WHERE pn.person_id = c.person_id AND pn.voided = 0
        ORDER BY pn.preferred DESC, pn.date_created DESC, pn.person_name_id DESC
        LIMIT 1
    ) AS "Patient name",

    /* Attributes 33 and 32 are sometimes entered the wrong way round, so each value is */
    /* classified by content: date-like text is the date of birth, anything else is sex. */
    COALESCE(
        CASE WHEN c.attr33 REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN NULL ELSE c.attr33 END,
        CASE WHEN c.attr32 REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN NULL ELSE c.attr32 END,
        p.gender
    ) AS "Sex",

    COALESCE(
        CASE WHEN c.attr32 REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN LEFT(c.attr32, 10) END,
        CASE WHEN c.attr33 REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN LEFT(c.attr33, 10) END,
        CAST(p.birthdate AS CHAR)
    ) AS "Date of birth",

    (
        SELECT o.value_numeric
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 1187
              AND o.voided = 0
              AND o.value_numeric IS NOT NULL
        ORDER BY o.obs_datetime ASC, o.obs_id ASC
        LIMIT 1
    ) AS "CD4 cell count baseline",

    (
        SELECT CASE o.value_coded
                WHEN 3662 THEN 'Work'
                WHEN 3664 THEN 'Ambulatory'
                WHEN 3663 THEN 'Bedridden'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 6382
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
        ORDER BY o.obs_datetime ASC, o.obs_id ASC
        LIMIT 1
    ) AS "Functional status",

    (
        SELECT CASE o.value_coded
                WHEN 2201 THEN '1c=AZT-3TC-NVP'
                WHEN 2210 THEN '2c=AZT-3TC-LPV/r'
                WHEN 2202 THEN '4c=AZT-3TC-NVP'
                WHEN 2203 THEN '1d=AZT-3TC-EFV'
                WHEN 2204 THEN '4d=AZT-3TC-EFV'
                WHEN 2205 THEN '1e=TDF-3TC-NVP'
                WHEN 2206 THEN 'TDF/3TC/NVP-Paediatric'
                WHEN 2208 THEN 'TDF/3TC/EFV-Paediatric'
                WHEN 2209 THEN '2d=TDF-3TC-LPV/r'
                WHEN 3672 THEN '1g=ABC-3TC-NVP'
                WHEN 3673 THEN '1h=ABC-3TC-EFV'
                WHEN 3676 THEN '2g=ABC-3TC-LPV/r'
                WHEN 3678 THEN '2i=AZT-3TC-TDF-LPV/r'
                WHEN 3679 THEN '4e=ABC-3TC-NVP'
                WHEN 3680 THEN '4f=ABC-3TC-EFV'
                WHEN 3681 THEN '5a=AZT-3TC-LPV/r'
                WHEN 3682 THEN '5b=ABC-3TC-LPV/r'
                WHEN 4678 THEN '1j=TDF-3TC-DTG'
                WHEN 4679 THEN '1k=ABC-3TC-DTG'
                WHEN 4680 THEN '1m=AZT-3TC-DTG'
                WHEN 4681 THEN '1n=TDF-3TC-LPV/r'
                WHEN 4682 THEN '1p=ABC-3TC-LPV/r'
                WHEN 4683 THEN '1q=AZT-3TC-LPV/r'
                WHEN 4684 THEN '4g=AZT-3TC-LPV/r'
                WHEN 4685 THEN '4h=ABC-3TC-LPV/r'
                WHEN 4686 THEN '4j=TDF-3TC-DTG (TLD)'
                WHEN 4687 THEN '4k=ABC-3TC-DTG'
                WHEN 4688 THEN '4l=AZT-3TC-DTG'
                WHEN 4689 THEN '2j=TDF-3TC-DRV/r'
                WHEN 4690 THEN '2k=ABC-3TC-DRV/r'
                WHEN 4691 THEN '2l=AZT-3TC-DRV/r'
                WHEN 4692 THEN '2m=TDF-3TC-RAL'
                WHEN 4693 THEN '2n=ABC-3TC-RAL'
                WHEN 4694 THEN '2o=AZT-3TC-RAL'
                WHEN 4695 THEN '2p=TDF-3TC-DTG'
                WHEN 4696 THEN '5c=ABC-3TC-DRV/r'
                WHEN 4697 THEN '5d=AZT-3TC-DRV/r'
                WHEN 4698 THEN '5e=AZT-3TC+ABC'
                WHEN 4699 THEN '5f=AZT-3TC-DTG'
                WHEN 4700 THEN '5g=AZT-3TC-ATV/r'
                WHEN 4701 THEN '5h=ABC-3TC-ATV/r'
                WHEN 4702 THEN '6c=RAL+ETV+DRV/r'
                WHEN 4703 THEN '6d=TDF-3TC-DRV/r+RAL'
                WHEN 4704 THEN '6e=RAL+DRV/r'
                WHEN 4705 THEN '6f=AZT+3TC+DRV/r+ETV'
                WHEN 4706 THEN '3d=TDF-DRV/r-RAL'
                WHEN 4707 THEN '3e=RAL-ETV/r-DRV/r'
                WHEN 4708 THEN '3f=DRV/r-DTG'
                WHEN 4709 THEN '3g=DRV/r-RAL'
                WHEN 4710 THEN '3h=LPV/r-RAL'
                WHEN 4714 THEN '1a=d4T-3TC-NVP'
                WHEN 2143 THEN 'Others'
                WHEN 4715 THEN '1b=d4T-3TC-EFV'
                WHEN 2207 THEN '1f=TDF-3TC-EFV'
                WHEN 4851 THEN '2s=AZT-3TC-TDF-DTG'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2250
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
        ORDER BY o.obs_datetime ASC, o.obs_id ASC
        LIMIT 1
    ) AS "Original regimen",

    (
        SELECT CASE
                WHEN o.value_coded IN (1, 2146) THEN 'Yes'
                WHEN o.value_coded IN (2, 2147) THEN 'No'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 6519
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
        ORDER BY o.obs_datetime ASC, o.obs_id ASC
        LIMIT 1
    ) AS "Pregnancy status",

    (
        SELECT CASE o.value_coded
                WHEN 2167 THEN 'Stage I'
                WHEN 2168 THEN 'Stage II'
                WHEN 2169 THEN 'Stage III'
                WHEN 2170 THEN 'Stage IV'
                WHEN 3084 THEN 'T1 Tumor Stage'
                WHEN 3085 THEN 'T2 Tumor Stage'
                WHEN 3086 THEN 'T3 Tumor Stage'
                WHEN 3087 THEN 'T4 Tumor Stage'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2342
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
        ORDER BY o.obs_datetime ASC, o.obs_id ASC
        LIMIT 1
    ) AS "WHO clinical stage",

    (
        SELECT CASE o.value_coded
                WHEN 2146 THEN 'Yes'
                WHEN 2147 THEN 'No'
                WHEN 2928 THEN 'Treatment complete'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2227
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
              AND o.obs_datetime < DATE_ADD(c.month12, INTERVAL 1 DAY)
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "TPT",

    (
        SELECT CAST(o.value_datetime AS DATE)
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2237
              AND o.voided = 0
              AND o.value_datetime IS NOT NULL
              AND o.value_datetime < DATE_ADD(c.month12, INTERVAL 1 DAY)
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "TB Treatment start",

    (
        SELECT CASE o.value_coded
                WHEN 5164 THEN 'Discharged'
                WHEN 5163 THEN 'Self Discharged'
                WHEN 2922 THEN 'Referred'
                WHEN 3164 THEN 'Dead'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 5162
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
              AND o.obs_datetime >= c.art_start
              AND o.obs_datetime < DATE_ADD(c.month12, INTERVAL 1 DAY)
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Follow up outcome at 12 months",

    (
        SELECT o.value_numeric
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2256
              AND o.voided = 0
              AND o.value_numeric IS NOT NULL
              AND o.obs_datetime >= DATE_SUB(c.month12, INTERVAL 3 MONTH)
              AND o.obs_datetime < DATE_ADD(DATE_ADD(c.month12, INTERVAL 3 MONTH), INTERVAL 1 DAY)
        ORDER BY ABS(DATEDIFF(o.obs_datetime, c.month12)), o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "CD4 cell count at 12 months",

    (
        SELECT CASE o.value_coded
                WHEN 2201 THEN '1c=AZT-3TC-NVP'
                WHEN 2210 THEN '2c=AZT-3TC-LPV/r'
                WHEN 2202 THEN '4c=AZT-3TC-NVP'
                WHEN 2203 THEN '1d=AZT-3TC-EFV'
                WHEN 2204 THEN '4d=AZT-3TC-EFV'
                WHEN 2205 THEN '1e=TDF-3TC-NVP'
                WHEN 2206 THEN 'TDF/3TC/NVP-Paediatric'
                WHEN 2208 THEN 'TDF/3TC/EFV-Paediatric'
                WHEN 2209 THEN '2d=TDF-3TC-LPV/r'
                WHEN 3672 THEN '1g=ABC-3TC-NVP'
                WHEN 3673 THEN '1h=ABC-3TC-EFV'
                WHEN 3676 THEN '2g=ABC-3TC-LPV/r'
                WHEN 3678 THEN '2i=AZT-3TC-TDF-LPV/r'
                WHEN 3679 THEN '4e=ABC-3TC-NVP'
                WHEN 3680 THEN '4f=ABC-3TC-EFV'
                WHEN 3681 THEN '5a=AZT-3TC-LPV/r'
                WHEN 3682 THEN '5b=ABC-3TC-LPV/r'
                WHEN 4678 THEN '1j=TDF-3TC-DTG'
                WHEN 4679 THEN '1k=ABC-3TC-DTG'
                WHEN 4680 THEN '1m=AZT-3TC-DTG'
                WHEN 4681 THEN '1n=TDF-3TC-LPV/r'
                WHEN 4682 THEN '1p=ABC-3TC-LPV/r'
                WHEN 4683 THEN '1q=AZT-3TC-LPV/r'
                WHEN 4684 THEN '4g=AZT-3TC-LPV/r'
                WHEN 4685 THEN '4h=ABC-3TC-LPV/r'
                WHEN 4686 THEN '4j=TDF-3TC-DTG (TLD)'
                WHEN 4687 THEN '4k=ABC-3TC-DTG'
                WHEN 4688 THEN '4l=AZT-3TC-DTG'
                WHEN 4689 THEN '2j=TDF-3TC-DRV/r'
                WHEN 4690 THEN '2k=ABC-3TC-DRV/r'
                WHEN 4691 THEN '2l=AZT-3TC-DRV/r'
                WHEN 4692 THEN '2m=TDF-3TC-RAL'
                WHEN 4693 THEN '2n=ABC-3TC-RAL'
                WHEN 4694 THEN '2o=AZT-3TC-RAL'
                WHEN 4695 THEN '2p=TDF-3TC-DTG'
                WHEN 4696 THEN '5c=ABC-3TC-DRV/r'
                WHEN 4697 THEN '5d=AZT-3TC-DRV/r'
                WHEN 4698 THEN '5e=AZT-3TC+ABC'
                WHEN 4699 THEN '5f=AZT-3TC-DTG'
                WHEN 4700 THEN '5g=AZT-3TC-ATV/r'
                WHEN 4701 THEN '5h=ABC-3TC-ATV/r'
                WHEN 4702 THEN '6c=RAL+ETV+DRV/r'
                WHEN 4703 THEN '6d=TDF-3TC-DRV/r+RAL'
                WHEN 4704 THEN '6e=RAL+DRV/r'
                WHEN 4705 THEN '6f=AZT+3TC+DRV/r+ETV'
                WHEN 4706 THEN '3d=TDF-DRV/r-RAL'
                WHEN 4707 THEN '3e=RAL-ETV/r-DRV/r'
                WHEN 4708 THEN '3f=DRV/r-DTG'
                WHEN 4709 THEN '3g=DRV/r-RAL'
                WHEN 4710 THEN '3h=LPV/r-RAL'
                WHEN 4714 THEN '1a=d4T-3TC-NVP'
                WHEN 2143 THEN 'Others'
                WHEN 4715 THEN '1b=d4T-3TC-EFV'
                WHEN 2207 THEN '1f=TDF-3TC-EFV'
                WHEN 4851 THEN '2s=AZT-3TC-TDF-DTG'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2250
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
              AND o.obs_datetime >= c.art_start
              AND o.obs_datetime < DATE_ADD(c.month12, INTERVAL 1 DAY)
              AND c.month12 <= CURDATE()
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Regimen at 12 months",

    (
        SELECT CASE o.value_coded
                WHEN 4265 THEN 'Greater or equals to 20'
                WHEN 4264 THEN 'Less than 20'
                WHEN 4263 THEN 'Undetectable'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 4266
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
              AND o.obs_datetime >= DATE_SUB(c.month12, INTERVAL 3 MONTH)
              AND o.obs_datetime < DATE_ADD(DATE_ADD(c.month12, INTERVAL 3 MONTH), INTERVAL 1 DAY)
        ORDER BY ABS(DATEDIFF(o.obs_datetime, c.month12)), o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Viral load at 12 months",

    (
        SELECT CASE o.value_coded
                WHEN 3709 THEN 'No signs'
                WHEN 1876 THEN 'Suspected / Probable'
                WHEN 3639 THEN 'On TB treatment'
                WHEN 5849 THEN 'On DR TB Treatment'
                WHEN 6415 THEN 'Newly initiated on TB treatment'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 3710
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
              AND o.obs_datetime >= DATE_SUB(c.month12, INTERVAL 3 MONTH)
              AND o.obs_datetime < DATE_ADD(DATE_ADD(c.month12, INTERVAL 3 MONTH), INTERVAL 1 DAY)
        ORDER BY ABS(DATEDIFF(o.obs_datetime, c.month12)), o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "TB status at 12 months",

    CASE WHEN EXISTS (
        SELECT 1
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 4157 AND o.value_coded = 2146 AND o.voided = 0
    ) THEN 'Yes' ELSE 'No' END AS "Substitution within First line Regimen",

    (
        SELECT CASE o.value_coded
                WHEN 2275 THEN 'Toxic Side Effect'
                WHEN 2141 THEN 'Pregnancy'
                WHEN 2276 THEN 'Risk of pregnancy'
                WHEN 2277 THEN 'Newly diagnosed TB'
                WHEN 2278 THEN 'New drug available'
                WHEN 2279 THEN 'Drug stockout'
                WHEN 2143 THEN 'Others'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2280
              AND o.voided = 0
              AND o.value_coded IS NOT NULL
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Reason for regimen change first line",

    CASE WHEN EXISTS (
        SELECT 1
        FROM obs o
        INNER JOIN obs r ON r.person_id = o.person_id
              AND r.encounter_id = o.encounter_id
              AND r.concept_id = 2268 AND r.voided = 0
              AND r.value_coded IN (2210, 2209, 3674, 3675, 3676, 3677, 3678, 4689, 4690, 4691, 4692, 4693, 4694, 4695, 4851)
        WHERE o.person_id = c.person_id
              AND o.concept_id = 4158 AND o.value_coded = 2146 AND o.voided = 0
    ) THEN 'Yes' ELSE 'No' END AS "Was there regimen switch 2nd line",

    (
        SELECT CASE o.value_coded
                WHEN 2269 THEN 'Clinical treatment failure'
                WHEN 2270 THEN 'Immunological failure'
                WHEN 2271 THEN 'Virologic failure'
                WHEN 2143 THEN 'Others'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        INNER JOIN obs r ON r.person_id = o.person_id
              AND r.encounter_id = o.encounter_id
              AND r.concept_id = 2268 AND r.voided = 0
              AND r.value_coded IN (2210, 2209, 3674, 3675, 3676, 3677, 3678, 4689, 4690, 4691, 4692, 4693, 4694, 4695, 4851)
        INNER JOIN obs s ON s.person_id = o.person_id
              AND s.encounter_id = o.encounter_id
              AND s.concept_id = 4158 AND s.value_coded = 2146 AND s.voided = 0
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2272 AND o.voided = 0
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Reason for switch 2nd line",

    (
        SELECT CASE o.value_coded
                WHEN 2210 THEN '2c=AZT-3TC-LPV/r'
                WHEN 2209 THEN '2d=TDF-3TC-LPV/r'
                WHEN 3674 THEN '2e=AZT-3TC-ATV/r'
                WHEN 3675 THEN '2f=TDF-3TC-ATV/r'
                WHEN 3676 THEN '2g=ABC-3TC-LPV/r'
                WHEN 3677 THEN '2h=ABC-3TC-ATV/r'
                WHEN 3678 THEN '2i=AZT-3TC-TDF-LPV/r'
                WHEN 4689 THEN '2j=TDF-3TC-DRV/r'
                WHEN 4690 THEN '2k=ABC-3TC-DRV/r'
                WHEN 4691 THEN '2l=AZT-3TC-DRV/r'
                WHEN 4692 THEN '2m=TDF-3TC-RAL'
                WHEN 4693 THEN '2n=ABC-3TC-RAL'
                WHEN 4694 THEN '2o=AZT-3TC-RAL'
                WHEN 4695 THEN '2p=TDF-3TC-DTG'
                WHEN 4851 THEN '2s=AZT-3TC-TDF-DTG'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        INNER JOIN obs s ON s.person_id = o.person_id
              AND s.encounter_id = o.encounter_id
              AND s.concept_id = 4158 AND s.value_coded = 2146 AND s.voided = 0
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2268 AND o.voided = 0
              AND o.value_coded IN (2210, 2209, 3674, 3675, 3676, 3677, 3678, 4689, 4690, 4691, 4692, 4693, 4694, 4695, 4851)
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Regimen 2nd line",

    CASE WHEN EXISTS (
        SELECT 1
        FROM obs o
        INNER JOIN obs r ON r.person_id = o.person_id
              AND r.encounter_id = o.encounter_id
              AND r.concept_id = 2268 AND r.voided = 0
              AND r.value_coded IN (3683, 3684, 3685, 4707, 4708, 4709, 4710)
        WHERE o.person_id = c.person_id
              AND o.concept_id = 4158 AND o.value_coded = 2146 AND o.voided = 0
    ) THEN 'Yes' ELSE 'No' END AS "Was there regimen switch 3rd line",

    (
        SELECT CASE o.value_coded
                WHEN 2269 THEN 'Clinical treatment failure'
                WHEN 2270 THEN 'Immunological failure'
                WHEN 2271 THEN 'Virologic failure'
                WHEN 2143 THEN 'Others'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        INNER JOIN obs r ON r.person_id = o.person_id
              AND r.encounter_id = o.encounter_id
              AND r.concept_id = 2268 AND r.voided = 0
              AND r.value_coded IN (3683, 3684, 3685, 4707, 4708, 4709, 4710)
        INNER JOIN obs s ON s.person_id = o.person_id
              AND s.encounter_id = o.encounter_id
              AND s.concept_id = 4158 AND s.value_coded = 2146 AND s.voided = 0
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2272 AND o.voided = 0
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Reason for switch 3rd line",

    (
        SELECT CASE o.value_coded
                WHEN 3683 THEN '3a=RAL-3TC-LPV/r'
                WHEN 3684 THEN '3b=TDF-3TC-RAL-DRV/r'
                WHEN 3685 THEN '3c=RAL-EFV-DRV/r'
                WHEN 4707 THEN '3e=RAL-ETV/r-DRV/r'
                WHEN 4708 THEN '3f=DRV/r-DTG'
                WHEN 4709 THEN '3g=DRV/r-RAL'
                WHEN 4710 THEN '3h=LPV/r-RAL'
                ELSE (SELECT cn.name FROM concept_name cn WHERE cn.concept_id = o.value_coded AND cn.voided = 0 AND cn.locale = 'en' AND cn.concept_name_type = 'FULLY_SPECIFIED' LIMIT 1)
            END
        FROM obs o
        INNER JOIN obs s ON s.person_id = o.person_id
              AND s.encounter_id = o.encounter_id
              AND s.concept_id = 4158 AND s.value_coded = 2146 AND s.voided = 0
        WHERE o.person_id = c.person_id
              AND o.concept_id = 2268 AND o.voided = 0
              AND o.value_coded IN (3683, 3684, 3685, 4707, 4708, 4709, 4710)
        ORDER BY o.obs_datetime DESC, o.obs_id DESC
        LIMIT 1
    ) AS "Regimen 3rd line"

FROM (
    /* Cohort: ART start date (concept 2249) within the report period. */
    /* Only the most recently recorded ART start date per patient is used. */
    SELECT
        a.person_id,
        a.encounter_id,
        CAST(a.value_datetime AS DATE) AS art_start,
        DATE_ADD(CAST(a.value_datetime AS DATE), INTERVAL 12 MONTH) AS month12,
        (
            SELECT NULLIF(TRIM(pa.value), '')
            FROM person_attribute pa
            WHERE pa.person_id = a.person_id AND pa.person_attribute_type_id = 33 AND pa.voided = 0
            ORDER BY pa.date_created DESC, pa.person_attribute_id DESC
            LIMIT 1
        ) AS attr33,
        (
            SELECT NULLIF(TRIM(pa.value), '')
            FROM person_attribute pa
            WHERE pa.person_id = a.person_id AND pa.person_attribute_type_id = 32 AND pa.voided = 0
            ORDER BY pa.date_created DESC, pa.person_attribute_id DESC
            LIMIT 1
        ) AS attr32
    FROM obs a
    WHERE a.concept_id = 2249
          AND a.voided = 0
          AND a.value_datetime >= CAST('#startDate#' AS DATE)
          AND a.value_datetime < DATE_ADD(CAST('#endDate#' AS DATE), INTERVAL 1 DAY)
          AND NOT EXISTS (
              SELECT 1
              FROM obs n
              WHERE n.person_id = a.person_id
                    AND n.concept_id = 2249
                    AND n.voided = 0
                    AND n.value_datetime IS NOT NULL
                    AND (n.obs_datetime > a.obs_datetime
                         OR (n.obs_datetime = a.obs_datetime AND n.obs_id > a.obs_id))
          )
) c
INNER JOIN patient pt ON pt.patient_id = c.person_id AND pt.voided = 0
INNER JOIN person p ON p.person_id = c.person_id AND p.voided = 0
LEFT JOIN encounter e ON e.encounter_id = c.encounter_id
LEFT JOIN location loc ON loc.location_id = e.location_id
LEFT JOIN location parent_loc ON parent_loc.location_id = loc.parent_location
ORDER BY c.art_start, c.person_id