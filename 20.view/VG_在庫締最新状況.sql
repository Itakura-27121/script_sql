if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VG_在庫締最新状況]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VG_在庫締最新状況]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VG_在庫締最新状況]
 *  備考        : 
 *  更新履歴    : Rev 21.1.14  No.181 在庫締と在庫操作のタイミング重複時の不正データ生成回避対応（s-1078） by 鈴木
 ************************************************************************/


    CREATE VIEW VG_在庫締最新状況
    
    AS
    
    SELECT M_企業.企業CD
         , IsNulL(G_在庫締管理F.締年月, '') AS 締年月
         , IsNull(G_在庫締管理F.処理ｽﾃｰﾀｽ, 0) AS 処理ｽﾃｰﾀｽ
      FROM M_企業
      LEFT JOIN
           G_在庫締管理F
        ON G_在庫締管理F.企業CD = M_企業.企業CD
       AND NOT EXISTS
           (SELECT *
              FROM G_在庫締管理F TMP
             WHERE TMP.企業CD = G_在庫締管理F.企業CD
               AND TMP.締年月 > G_在庫締管理F.締年月
           )

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

