--*************************************************************
--****** オブジェクト : View [VM_店舗仕入単価端数設定]
--****** 更新履歴     : Revision 11.10.14 新規作成 By 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_店舗仕入単価端数設定') and sysstat & 0xf = 2)
	drop view VM_店舗仕入単価端数設定
GO



CREATE VIEW VM_店舗仕入単価端数設定

AS

SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , IsNull(WK_店舗仕入単価端数設定_FC.端数桁数    , WK_店舗仕入単価端数設定_企業.端数桁数    ) AS 端数桁数
     , IsNull(WK_店舗仕入単価端数設定_FC.端数処理区分, WK_店舗仕入単価端数設定_企業.端数処理区分) AS 端数処理区分
  FROM M_店舗
  /* 企業 設定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価端数設定
         WHERE M_店舗仕入単価端数設定.FCｵｰﾅｰ企業CD = 0
       ) WK_店舗仕入単価端数設定_企業
    ON M_店舗.企業CD = WK_店舗仕入単価端数設定_企業.企業CD
  /* FC 設定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価端数設定
         WHERE M_店舗仕入単価端数設定.FCｵｰﾅｰ企業CD <> 0
       ) WK_店舗仕入単価端数設定_FC
    ON M_店舗.企業CD       = WK_店舗仕入単価端数設定_FC.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD = WK_店舗仕入単価端数設定_FC.FCｵｰﾅｰ企業CD
   AND IsNull(WK_店舗仕入単価端数設定_FC.端数桁数, WK_店舗仕入単価端数設定_企業.端数桁数) Is Not Null


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




