if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VZ_トランザクションログ使用率]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VZ_トランザクションログ使用率]
GO
    

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VZ_トランザクションログ使用率]
 *  備考        : 各データベースのトランザクションログ使用率（%）を返却するViewです。
 *              : 閾値を超過した場合に警告としてTWP370よりメール送信される想定です。
 *              : 閾値は当View内でなくTWP370関連のテーブルにて設定してください。
 *  更新履歴    : Rev 25.7.11  V2A9-1246 勤怠DB トランザクションログについて（help-14134） by 松本
 ************************************************************************/


    CREATE VIEW VZ_トランザクションログ使用率
    
    AS
    
    SELECT 
       d.name AS DB名
     , ROUND((s.active_log_size_mb / s.total_log_size_mb) * 100, 2) AS 使用率
    FROM sys.databases AS d
    CROSS APPLY sys.dm_db_log_stats(d.database_id) AS s

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO