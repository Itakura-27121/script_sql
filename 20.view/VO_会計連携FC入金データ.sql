--*************************************************************
--****** オブジェクト : ビュー [toho].[VO_会計連携FC入金データ]
--****** 更新履歴 　　: Rev 11.11.10 新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VO_会計連携FC入金データ') and sysstat & 0xf = 2)
	drop view VO_会計連携FC入金データ
GO

CREATE VIEW VO_会計連携FC入金データ

AS

SELECT 企業CD
     , FCｵｰﾅｰ企業CD AS FC企業CD
     , 入金日付
     , 0 AS 入金区分
     , 入金金額
  FROM O_入金
 WHERE 入金金額 <> 0
 UNION ALL
SELECT 企業CD
     , FCｵｰﾅｰ企業CD AS FC企業CD
     , 入金日付
     , 1 AS 入金区分
     , 振込手数料 AS 入金金額
  FROM O_入金
 WHERE 振込手数料 <> 0
 UNION ALL
SELECT 企業CD
     , FCｵｰﾅｰ企業CD AS FC企業CD
     , 入金日付
     , 2 AS 入金区分
     , 調整金額 AS 入金金額
  FROM O_入金
 WHERE 調整金額 <> 0

GO

