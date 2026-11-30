{{ config(materialized='table') }}

SELECT
  CAST(vessel_type_id AS SMALLINT) AS vessel_type_id ,
  CAST(type_code AS VARCHAR(20)) AS type_code ,
  CAST(type_name AS VARCHAR(40)) AS type_name ,
  CAST(is_cargo AS BIT) AS is_cargo

FROM(
   VALUES
    (1 ,'container','Container', 1) ,
    (2 , 'dry_bulk', 'Dry Bulk', 1) ,
    (3, 'general_cargo', 'General Cargo', 1),
    (4, 'roro', 'RoRo', 1),
    (5, 'tanker', 'Tanker', 1)
   ) AS V(vessel_type_id, type_code, type_name, is_cargo)