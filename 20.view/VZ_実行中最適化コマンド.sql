if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VZ_実行中最適化コマンド]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VZ_実行中最適化コマンド]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VZ_実行中最適化コマンド]
 *  備考        : 実行中のコマンドのうち、最適化やINDEX関連の操作に費やしている時間（分）を返却するViewです。
 *              : 閾値を超過した場合に警告としてTWP370よりメール送信される想定です。
 *              : 閾値は当View内でなくTWP370関連のテーブルにて設定してください。
 *  更新履歴    : Rev 25.7.11  V2A9-1246 勤怠DB トランザクションログについて（help-14134） by 松本
 ************************************************************************/


    CREATE VIEW VZ_実行中最適化コマンド

    AS

    SELECT
       r.session_id
     , r.command
     , DB_NAME(r.database_id) AS database_name
     , r.start_time
     , CAST(ROUND(r.total_elapsed_time / 1000.0 / 60.0, 2) AS DECIMAL(10, 2)) AS elapsed_minutes
    FROM sys.dm_exec_requests AS r
    OUTER APPLY sys.dm_exec_input_buffer(r.session_id, r.request_id) AS i
    WHERE r.command LIKE '%INDEX%'
       OR r.command LIKE 'DBCC%'

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO