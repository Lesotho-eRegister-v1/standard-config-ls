SELECT * FROM (

SELECT
    (SELECT pi.identifier FROM patient_identifier pi
      WHERE pi.patient_id = t.person_id AND pi.identifier_type = 3 AND pi.voided = 0
      ORDER BY pi.preferred DESC, pi.date_created DESC LIMIT 1) AS Patient_Identifier,
    (SELECT CONCAT_WS(' ', pn.given_name, pn.middle_name, pn.family_name) FROM person_name pn
      WHERE pn.person_id = t.person_id AND pn.voided = 0
      ORDER BY pn.preferred DESC, pn.date_created DESC LIMIT 1) AS Patient_Name,
    TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) AS Age,
    p.gender AS Gender,
    CASE
        WHEN TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) IS NULL THEN 'Unknown'
        WHEN TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) < 1 THEN '<1'
        WHEN TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) < 5 THEN '1-4'
        WHEN TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) >= 50 THEN '50+'
        ELSE CONCAT(FLOOR(TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) / 5) * 5, '-', FLOOR(TIMESTAMPDIFF(YEAR, p.birthdate, t.distribution_date) / 5) * 5 + 4)
    END AS age_group,
    'Self-Test' AS HIV_Testing_Initiation,
    (SELECT cn.name FROM concept_name cn
          WHERE cn.concept_id = t.status_id AND cn.concept_name_type = 'FULLY_SPECIFIED'
            AND cn.locale = 'en' AND cn.voided = 0 LIMIT 1) AS HIV_Status,
    DATE(t.distribution_date) AS Distribution_Date,
    l.name AS Location_Name,
    t.primary_distributed AS `Primary Distributed`,
    t.secondary_distributed AS `Secondary Distributed`,
    CASE WHEN t.status_id IS NOT NULL AND t.primary_distributed IS NOT NULL THEN 'Primary' END AS `Returned Kits`,
    NULL AS Collected_By,
    NULL AS Kit_Collected_For,
    NULL AS Contact_Number
FROM (
    SELECT
        x.person_id, x.encounter_id, x.distribution_date,
        MAX(CASE WHEN o.concept_id = 4844 AND g.obs_id IS NULL THEN o.value_coded END) AS status_id,
        GROUP_CONCAT(DISTINCT CASE WHEN o.concept_id = 4833 AND o.value_coded IN (4834, 6535)
                                   THEN cn.name END SEPARATOR ', ') AS primary_distributed,
        GROUP_CONCAT(DISTINCT CASE WHEN o.concept_id = 4833 AND o.value_coded = 4835
                                   THEN cn.name END SEPARATOR ', ') AS secondary_distributed
    FROM (
    SELECT d.person_id, d.encounter_id, MIN(d.value_datetime) AS distribution_date
    FROM obs d
    WHERE d.concept_id = 4824 AND d.voided = 0
        AND d.value_datetime >= '#startDate#'
        AND d.value_datetime < DATE_ADD('#endDate#', INTERVAL 1 DAY)
    GROUP BY d.person_id, d.encounter_id
    ) x
    LEFT JOIN obs o ON o.encounter_id = x.encounter_id AND o.person_id = x.person_id
        AND o.concept_id IN (4833, 4844) AND o.voided = 0
    LEFT JOIN obs g ON g.obs_id = o.obs_group_id AND g.concept_id = 4967
    LEFT JOIN concept_name cn ON cn.concept_id = o.value_coded
        AND cn.concept_name_type = 'FULLY_SPECIFIED' AND cn.locale = 'en' AND cn.voided = 0
    GROUP BY x.person_id, x.encounter_id, x.distribution_date
) t
INNER JOIN person p ON p.person_id = t.person_id AND p.voided = 0
INNER JOIN patient pt ON pt.patient_id = t.person_id AND pt.voided = 0
INNER JOIN encounter e ON e.encounter_id = t.encounter_id AND e.voided = 0
LEFT JOIN location l ON l.location_id = e.location_id

UNION ALL

SELECT
    NULL,
    CONCAT_WS(' ', b.first_name, b.last_name),
    b.age,
    CASE b.gender WHEN 'Male' THEN 'M' WHEN 'Female' THEN 'F' ELSE b.gender END,
    CASE
        WHEN b.age IS NULL THEN 'Unknown'
        WHEN b.age < 1 THEN '<1'
        WHEN b.age < 5 THEN '1-4'
        WHEN b.age >= 50 THEN '50+'
        ELSE CONCAT(FLOOR(b.age / 5) * 5, '-', FLOOR(b.age / 5) * 5 + 4)
    END,
    'Self-Test',
    (SELECT cn.name FROM concept_name cn
          WHERE cn.concept_id = b.status_id AND cn.concept_name_type = 'FULLY_SPECIFIED'
            AND cn.locale = 'en' AND cn.voided = 0 LIMIT 1),
    DATE(b.distribution_date),
    l.name,
    NULL,
    (SELECT cn.name FROM concept_name cn
      WHERE cn.concept_id = 4835 AND cn.concept_name_type = 'FULLY_SPECIFIED'
        AND cn.locale = 'en' AND cn.voided = 0 LIMIT 1),
    CASE WHEN b.status_id IS NOT NULL THEN 'Secondary' END,
    (SELECT pi.identifier FROM patient_identifier pi
      WHERE pi.patient_id = b.person_id AND pi.identifier_type = 3 AND pi.voided = 0
      ORDER BY pi.preferred DESC, pi.date_created DESC LIMIT 1),
    b.collected_for,
    b.contact_number
FROM (
    SELECT
        x.person_id, x.encounter_id, x.distribution_date, g.obs_id,
        MAX(CASE WHEN m.concept_id = 4968 THEN m.value_text END) AS first_name,
        MAX(CASE WHEN m.concept_id = 4969 THEN m.value_text END) AS last_name,
        CAST(MAX(CASE WHEN m.concept_id = 4971 THEN COALESCE(m.value_numeric, m.value_text) END) AS UNSIGNED) AS age,
        MAX(CASE WHEN m.concept_id = 4970 THEN COALESCE(mn.name, m.value_text) END) AS gender,
        MAX(CASE WHEN m.concept_id = 4844 THEN m.value_coded END) AS status_id,
        MAX(CASE WHEN m.concept_id = 4836 THEN COALESCE(mn.name, m.value_text) END) AS collected_for,
        MAX(CASE WHEN m.concept_id = 6566 THEN COALESCE(m.value_text, m.value_numeric) END) AS contact_number
    FROM (
    SELECT d.person_id, d.encounter_id, MIN(d.value_datetime) AS distribution_date
    FROM obs d
    WHERE d.concept_id = 4824 AND d.voided = 0
        AND d.value_datetime >= '#startDate#'
        AND d.value_datetime < DATE_ADD('#endDate#', INTERVAL 1 DAY)
    GROUP BY d.person_id, d.encounter_id
    ) x
    INNER JOIN obs g ON g.encounter_id = x.encounter_id AND g.person_id = x.person_id
        AND g.concept_id = 4967 AND g.voided = 0
    INNER JOIN obs m ON m.obs_group_id = g.obs_id AND m.voided = 0
    LEFT JOIN concept_name mn ON mn.concept_id = m.value_coded
        AND mn.concept_name_type = 'FULLY_SPECIFIED' AND mn.locale = 'en' AND mn.voided = 0
    GROUP BY x.person_id, x.encounter_id, x.distribution_date, g.obs_id
) b
INNER JOIN person p ON p.person_id = b.person_id AND p.voided = 0
INNER JOIN patient pt ON pt.patient_id = b.person_id AND pt.voided = 0
INNER JOIN encounter e ON e.encounter_id = b.encounter_id AND e.voided = 0
LEFT JOIN location l ON l.location_id = e.location_id

) r
ORDER BY r.Distribution_Date, r.Location_Name, r.Patient_Name;
