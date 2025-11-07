USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_売上ﾃﾞｰﾀ取込管理]    Script Date: 2016/07/14 21:54:16 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込管理]
GO

CREATE TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込管理]
ON   [dbo].[M_売上ﾃﾞｰﾀ取込管理]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名    :  TR_売上ﾃﾞｰﾀ取込管理
■  版数      :  001
■  機能概要  :  M_売上ﾃﾞｰﾀ取込管理の履歴保持対応
■  備考      :
■  更新履歴  :  2015/12/22   新規作成 by 八太
■            :  2017/01/26   売上速報取込ﾌﾗｸﾞ追加対応 by 鈴木
■            :  2017/03/31   16_083 TECPOS 客層別売上集信対応 by 八太
■            :  2017/06/26   No.16_077 売上取込エラー改善（POSCUBE) by 吉村み
■            :  2018/07/05   No.18_034 売上データダウンロード項目追加の件② by 八太
■            :  Rev 19.8.22  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
■            :  Rev 20.10.19 No.182 POSCUBE日報とASPIT日報の差異解消の改修（s-1077） by 松尾
■            :  Rev 21.11.11 No.215 スマレジとの売上連携対応（s-1091） by 井上
■            :  Rev 25.11.7  V2A9-1245 総売上金額算出方法の仕様改修について（s-1421） by 森口
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

  SET @Kigyo = Null
  
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.企業CD  = INSERTED.企業CD
    AND DELETED.店舗CD  = INSERTED.店舗CD
    AND DELETED.POS種別 = INSERTED.POS種別
  WHERE
       DELETED.[企業CD]                      <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]                      <> INSERTED.[店舗CD]
    OR DELETED.[POS種別]                     <> INSERTED.[POS種別]
    OR DELETED.[端末番号]                    <> INSERTED.[端末番号]
    OR DELETED.[POS企業CD]                   <> INSERTED.[POS企業CD]
    OR DELETED.[値引区分ﾏｽﾀ取込ﾌﾗｸﾞ]         <> INSERTED.[値引区分ﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[売上区分ﾏｽﾀ取込ﾌﾗｸﾞ]         <> INSERTED.[売上区分ﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰﾏｽﾀ取込ﾌﾗｸﾞ]             <> INSERTED.[ﾒﾆｭｰﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰ部門ﾏｽﾀ取込ﾌﾗｸﾞ]         <> INSERTED.[ﾒﾆｭｰ部門ﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[客層ﾏｽﾀ取込ﾌﾗｸﾞ]             <> INSERTED.[客層ﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[ｸﾚｼﾞｯﾄ会社ﾏｽﾀ取込ﾌﾗｸﾞ]       <> INSERTED.[ｸﾚｼﾞｯﾄ会社ﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰ別税ﾌﾗｸﾞ]                <> INSERTED.[ﾒﾆｭｰ別税ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰ別単品値引ﾌﾗｸﾞ]          <> INSERTED.[ﾒﾆｭｰ別単品値引ﾌﾗｸﾞ]
    OR DELETED.[時間別税抜ﾌﾗｸﾞ]              <> INSERTED.[時間別税抜ﾌﾗｸﾞ]
    OR DELETED.[時間別単品値引ﾌﾗｸﾞ]          <> INSERTED.[時間別単品値引ﾌﾗｸﾞ]
    OR DELETED.[時間別席料ﾌﾗｸﾞ]              <> INSERTED.[時間別席料ﾌﾗｸﾞ]
    OR DELETED.[時間別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]           <> INSERTED.[時間別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
    OR DELETED.[時間別値引ﾌﾗｸﾞ]              <> INSERTED.[時間別値引ﾌﾗｸﾞ]
    OR DELETED.[客層別税ﾌﾗｸﾞ]                <> INSERTED.[客層別税ﾌﾗｸﾞ]
    OR DELETED.[客層別単品値引ﾌﾗｸﾞ]          <> INSERTED.[客層別単品値引ﾌﾗｸﾞ]
    OR DELETED.[客層別席料ﾌﾗｸﾞ]              <> INSERTED.[客層別席料ﾌﾗｸﾞ]
    OR DELETED.[客層別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]           <> INSERTED.[客層別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
    OR DELETED.[客層別値引ﾌﾗｸﾞ]              <> INSERTED.[客層別値引ﾌﾗｸﾞ]
    OR DELETED.[ﾁｹｯﾄ税抜ﾌﾗｸﾞ]                <> INSERTED.[ﾁｹｯﾄ税抜ﾌﾗｸﾞ]
    OR DELETED.[個別取込ﾌﾗｸﾞ]                <> INSERTED.[個別取込ﾌﾗｸﾞ]
    OR DELETED.[個別企業受信ﾊﾟｽ]             <> INSERTED.[個別企業受信ﾊﾟｽ]
    OR DELETED.[ﾃﾝﾎﾟｽﾌﾗｸﾞ]                   <> INSERTED.[ﾃﾝﾎﾟｽﾌﾗｸﾞ]
    OR DELETED.[NECACT部門使用区分]          <> INSERTED.[NECACT部門使用区分]
    OR DELETED.[時間別ﾒﾆｭｰ取込ﾌﾗｸﾞ]          <> INSERTED.[時間別ﾒﾆｭｰ取込ﾌﾗｸﾞ]
    OR DELETED.[INOUT取込ﾌﾗｸﾞ]               <> INSERTED.[INOUT取込ﾌﾗｸﾞ]
    OR DELETED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰCD]              <> INSERTED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰCD]
    OR DELETED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換CD]          <> INSERTED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換CD]
    OR DELETED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換名称]        <> INSERTED.[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換名称]
    OR DELETED.[営業日合算ﾌﾗｸﾞ]              <> INSERTED.[営業日合算ﾌﾗｸﾞ]
    OR DELETED.[店舗ﾒﾆｭｰ取込方法]            <> INSERTED.[店舗ﾒﾆｭｰ取込方法]
    OR DELETED.[個別結果送信ﾒｰﾙｱﾄﾞﾚｽ]        <> INSERTED.[個別結果送信ﾒｰﾙｱﾄﾞﾚｽ]
    OR DELETED.[上書ﾌﾗｸﾞ]                    <> INSERTED.[上書ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰﾏｽﾀ差分ﾌﾗｸﾞ]             <> INSERTED.[ﾒﾆｭｰﾏｽﾀ差分ﾌﾗｸﾞ]
    OR DELETED.[NEC合計値引401取込ﾌﾗｸﾞ]      <> INSERTED.[NEC合計値引401取込ﾌﾗｸﾞ]
    OR DELETED.[時間別取込ﾌﾗｸﾞ]              <> INSERTED.[時間別取込ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰ別取込ﾌﾗｸﾞ]              <> INSERTED.[ﾒﾆｭｰ別取込ﾌﾗｸﾞ]
    OR DELETED.[客層別取込ﾌﾗｸﾞ]              <> INSERTED.[客層別取込ﾌﾗｸﾞ]
    OR DELETED.[券売機設置台数]              <> INSERTED.[券売機設置台数]
    OR DELETED.[営業開始時刻]                <> INSERTED.[営業開始時刻]
    OR DELETED.[営業時刻区分]                <> INSERTED.[営業時刻区分]
    OR DELETED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ]                <> INSERTED.[ｻｰﾊﾞ優先ﾌﾗｸﾞ]
    OR DELETED.[時間別客層取込ﾌﾗｸﾞ]          <> INSERTED.[時間別客層取込ﾌﾗｸﾞ]
    OR DELETED.[支払明細取込ﾌﾗｸﾞ]            <> INSERTED.[支払明細取込ﾌﾗｸﾞ]
    OR DELETED.[値引明細取込ﾌﾗｸﾞ]            <> INSERTED.[値引明細取込ﾌﾗｸﾞ]
    OR DELETED.[ﾁｹｯﾄ売上取込ﾌﾗｸﾞ]            <> INSERTED.[ﾁｹｯﾄ売上取込ﾌﾗｸﾞ]
    OR DELETED.[ｸﾚｼﾞｯﾄ売上取込ﾌﾗｸﾞ]          <> INSERTED.[ｸﾚｼﾞｯﾄ売上取込ﾌﾗｸﾞ]
    OR DELETED.[取消明細取込ﾌﾗｸﾞ]            <> INSERTED.[取消明細取込ﾌﾗｸﾞ]
    OR DELETED.[売上速報取込ﾌﾗｸﾞ]            <> INSERTED.[売上速報取込ﾌﾗｸﾞ]
    OR DELETED.[TECﾌﾘｰ1集計区分]             <> INSERTED.[TECﾌﾘｰ1集計区分]
    OR DELETED.[TECﾌﾘｰ2集計区分]             <> INSERTED.[TECﾌﾘｰ2集計区分]
    OR DELETED.[TECﾌﾘｰ3集計区分]             <> INSERTED.[TECﾌﾘｰ3集計区分]
    OR DELETED.[TECﾒﾆｭｰ別ﾌﾘｰ集計区分]        <> INSERTED.[TECﾒﾆｭｰ別ﾌﾘｰ集計区分]
	OR DELETED.[TEC売上税抜計算]             <> INSERTED.[TEC売上税抜計算]
	OR DELETED.[TEC売上税抜計算端数処理区分] <> INSERTED.[TEC売上税抜計算端数処理区分]
	OR DELETED.[poscube軽減税率対応ﾌﾗｸﾞ]     <> INSERTED.[poscube軽減税率対応ﾌﾗｸﾞ]
    OR DELETED.[項目説明]                    <> INSERTED.[項目説明]
	OR DELETED.[ﾏｽﾀﾃﾞｰﾀ連携済ﾌﾗｸﾞ]           <> INSERTED.[ﾏｽﾀﾃﾞｰﾀ連携済ﾌﾗｸﾞ]
    OR DELETED.[ﾕｰｻﾞID]                      <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]                    <> INSERTED.[更新日付] 
    OR DELETED.[売上日判断基準日時]          <> INSERTED.[売上日判断基準日時]
    OR DELETED.[売上ﾁｹｯﾄﾏｽﾀ取込ﾌﾗｸﾞ]         <> INSERTED.[売上ﾁｹｯﾄﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ取込ﾌﾗｸﾞ]       <> INSERTED.[ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ取込ﾌﾗｸﾞ]
    OR DELETED.[日報単品値割引ﾌﾗｸﾞ]          <> INSERTED.[日報単品値割引ﾌﾗｸﾞ]
   	OR INSERTED.[企業CD] IS NULL 
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO M_履歴_売上ﾃﾞｰﾀ取込管理
    (  [企業CD]
      ,[店舗CD]
      ,[POS種別]
      ,[端末番号]
      ,[POS企業CD]
      ,[値引区分ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[売上区分ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ部門ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[客層ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ｸﾚｼﾞｯﾄ会社ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別税ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別単品値引ﾌﾗｸﾞ]
      ,[時間別税抜ﾌﾗｸﾞ]
      ,[時間別単品値引ﾌﾗｸﾞ]
      ,[時間別席料ﾌﾗｸﾞ]
      ,[時間別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
      ,[時間別値引ﾌﾗｸﾞ]
      ,[客層別税ﾌﾗｸﾞ]
      ,[客層別単品値引ﾌﾗｸﾞ]
      ,[客層別席料ﾌﾗｸﾞ]
      ,[客層別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
      ,[客層別値引ﾌﾗｸﾞ]
      ,[ﾁｹｯﾄ税抜ﾌﾗｸﾞ]
      ,[個別取込ﾌﾗｸﾞ]
      ,[個別企業受信ﾊﾟｽ]
      ,[ﾃﾝﾎﾟｽﾌﾗｸﾞ]
      ,[NECACT部門使用区分]
      ,[時間別ﾒﾆｭｰ取込ﾌﾗｸﾞ]
      ,[INOUT取込ﾌﾗｸﾞ]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰCD]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換CD]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換名称]
      ,[営業日合算ﾌﾗｸﾞ]
      ,[店舗ﾒﾆｭｰ取込方法]
      ,[個別結果送信ﾒｰﾙｱﾄﾞﾚｽ]
      ,[上書ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰﾏｽﾀ差分ﾌﾗｸﾞ]
      ,[NEC合計値引401取込ﾌﾗｸﾞ]
      ,[時間別取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別取込ﾌﾗｸﾞ]
      ,[客層別取込ﾌﾗｸﾞ]
      ,[券売機設置台数]
      ,[営業開始時刻]
      ,[営業時刻区分]
      ,[ｻｰﾊﾞ優先ﾌﾗｸﾞ]
      ,[時間別客層取込ﾌﾗｸﾞ]
      ,[支払明細取込ﾌﾗｸﾞ]
      ,[値引明細取込ﾌﾗｸﾞ]
      ,[ﾁｹｯﾄ売上取込ﾌﾗｸﾞ]
      ,[ｸﾚｼﾞｯﾄ売上取込ﾌﾗｸﾞ]
      ,[取消明細取込ﾌﾗｸﾞ]
      ,[売上速報取込ﾌﾗｸﾞ]
      ,[TECﾌﾘｰ1集計区分]
      ,[TECﾌﾘｰ2集計区分]
      ,[TECﾌﾘｰ3集計区分]
      ,[TECﾒﾆｭｰ別ﾌﾘｰ集計区分]
      ,[TEC売上税抜計算]
	  ,[TEC売上税抜計算端数処理区分]
	  ,[poscube軽減税率対応ﾌﾗｸﾞ]
	  ,[項目説明]
	  ,[ﾏｽﾀﾃﾞｰﾀ連携済ﾌﾗｸﾞ]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
      ,[売上日判断基準日時]
      ,[売上ﾁｹｯﾄﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[日報単品値割引ﾌﾗｸﾞ]
    )
    SELECT
       [企業CD]
      ,[店舗CD]
      ,[POS種別]
      ,[端末番号]
      ,[POS企業CD]
      ,[値引区分ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[売上区分ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ部門ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[客層ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ｸﾚｼﾞｯﾄ会社ﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別税ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別単品値引ﾌﾗｸﾞ]
      ,[時間別税抜ﾌﾗｸﾞ]
      ,[時間別単品値引ﾌﾗｸﾞ]
      ,[時間別席料ﾌﾗｸﾞ]
      ,[時間別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
      ,[時間別値引ﾌﾗｸﾞ]
      ,[客層別税ﾌﾗｸﾞ]
      ,[客層別単品値引ﾌﾗｸﾞ]
      ,[客層別席料ﾌﾗｸﾞ]
      ,[客層別ｻｰﾋﾞｽ料ﾌﾗｸﾞ]
      ,[客層別値引ﾌﾗｸﾞ]
      ,[ﾁｹｯﾄ税抜ﾌﾗｸﾞ]
      ,[個別取込ﾌﾗｸﾞ]
      ,[個別企業受信ﾊﾟｽ]
      ,[ﾃﾝﾎﾟｽﾌﾗｸﾞ]
      ,[NECACT部門使用区分]
      ,[時間別ﾒﾆｭｰ取込ﾌﾗｸﾞ]
      ,[INOUT取込ﾌﾗｸﾞ]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰCD]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換CD]
      ,[ﾃｲｸｱｳﾄ用ﾒﾆｭｰ置換名称]
      ,[営業日合算ﾌﾗｸﾞ]
      ,[店舗ﾒﾆｭｰ取込方法]
      ,[個別結果送信ﾒｰﾙｱﾄﾞﾚｽ]
      ,[上書ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰﾏｽﾀ差分ﾌﾗｸﾞ]
      ,[NEC合計値引401取込ﾌﾗｸﾞ]
      ,[時間別取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰ別取込ﾌﾗｸﾞ]
      ,[客層別取込ﾌﾗｸﾞ]
      ,[券売機設置台数]
      ,[営業開始時刻]
      ,[営業時刻区分]
      ,[ｻｰﾊﾞ優先ﾌﾗｸﾞ]
      ,[時間別客層取込ﾌﾗｸﾞ]
      ,[支払明細取込ﾌﾗｸﾞ]
      ,[値引明細取込ﾌﾗｸﾞ]
      ,[ﾁｹｯﾄ売上取込ﾌﾗｸﾞ]
      ,[ｸﾚｼﾞｯﾄ売上取込ﾌﾗｸﾞ]
      ,[取消明細取込ﾌﾗｸﾞ]
      ,[売上速報取込ﾌﾗｸﾞ]
      ,[TECﾌﾘｰ1集計区分]
      ,[TECﾌﾘｰ2集計区分]
      ,[TECﾌﾘｰ3集計区分]
      ,[TECﾒﾆｭｰ別ﾌﾘｰ集計区分]
      ,[TEC売上税抜計算]
	  ,[TEC売上税抜計算端数処理区分]
	  ,[poscube軽減税率対応ﾌﾗｸﾞ]
	  ,[項目説明]
	  ,[ﾏｽﾀﾃﾞｰﾀ連携済ﾌﾗｸﾞ]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
      ,[売上日判断基準日時]
      ,[売上ﾁｹｯﾄﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ取込ﾌﾗｸﾞ]
      ,[日報単品値割引ﾌﾗｸﾞ]
    FROM DELETED
  END
GO



