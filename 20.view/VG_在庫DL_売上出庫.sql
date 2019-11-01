--*************************************************************
--****** オブジェクト : ビュー [dbo].[VG_在庫DL_売上出庫]
--****** 備考         : パターン設定時の列情報取得用ビュー
--****** 更新履歴     : Rev 14.11.5  新規作成 鈴木
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_在庫DL_売上出庫') and sysstat & 0xf = 2)
	drop view VG_在庫DL_売上出庫
GO

CREATE VIEW VG_在庫DL_売上出庫

AS

SELECT *
  FROM VG_在庫DL_売上出庫2

GO

