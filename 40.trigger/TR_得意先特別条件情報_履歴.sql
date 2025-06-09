USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_得意先特別条件情報_履歴]    Script Date: 2025/06/06 17:38:22 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE  TRIGGER [dbo].[TR_得意先特別条件情報_履歴]
ON 	[dbo].[T_WF_得意先特別条件情報]
FOR UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_得意先特別条件情報_履歴
■	機能概要	:	T_WF_得意先特別条件情報変更時の履歴保持対応
■	備考		:
■	更新履歴	:  Rev 25.6.6 V2A9-415 V2A9-415 得意先特別条件設定を利用したリベート管理機能開発（s-1179） by 戸田	 
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @shinseiNo int

	SET @shinseiNo = Null
	
	SELECT @shinseiNo = DELETED.申請No
		FROM DELETED LEFT JOIN INSERTED
		ON DELETED.申請No = INSERTED.申請No
		AND DELETED.枝番 = INSERTED.枝番
		WHERE DELETED.申請No <> INSERTED.申請No
		OR DELETED.枝番 <> INSERTED.枝番
		OR DELETED.ステータスCD <> INSERTED.ステータスCD
		OR DELETED.ステータス更新日時 <> INSERTED.ステータス更新日時
		OR DELETED.回答区分 <> INSERTED.回答区分
		OR DELETED.仕入先CD <> INSERTED.仕入先CD
		OR DELETED.仕入先担当者CD <> INSERTED.仕入先担当者CD
		OR DELETED.仕入先通知メールアドレス <> INSERTED.仕入先通知メールアドレス
		OR DELETED.企業CD <> INSERTED.企業CD
		OR DELETED.店舗CD <> INSERTED.店舗CD
		OR DELETED.企業担当者 <> INSERTED.企業担当者
		OR DELETED.依頼日 <> INSERTED.依頼日
		OR DELETED.回答希望日 <> INSERTED.回答希望日	
		OR DELETED.得意先コード <> INSERTED.得意先コード	
		OR DELETED.得意先名 <> INSERTED.得意先名	
		OR DELETED.商品コード <> INSERTED.商品コード	
		OR DELETED.商品名 <> INSERTED.商品名	
		OR DELETED.入数 <> INSERTED.入数
		OR DELETED.通常NET <> INSERTED.通常NET
        OR DELETED.条件額 <> INSERTED.条件額
        OR DELETED.最終NET <> INSERTED.最終NET
        OR DELETED.通常NET入力可否フラグ <> INSERTED.通常NET入力可否フラグ
        OR DELETED.条件額入力可否フラグ <> INSERTED.通常NET入力可否フラグ
        OR DELETED.最終NET入力可否フラグ <> INSERTED.最終NET入力可否フラグ
        OR DELETED.開始日 <> INSERTED.開始日
        OR DELETED.終了日 <> INSERTED.終了日
        OR DELETED.継続区分 <> INSERTED.継続区分
        OR DELETED.仕入先提示_通常NET <> INSERTED.仕入先提示_通常NET
        OR DELETED.仕入先提示_条件額 <> INSERTED.仕入先提示_条件額
        OR DELETED.仕入先提示_最終NET <> INSERTED.仕入先提示_最終NET
        OR DELETED.仕入先提示_開始日 <> INSERTED.仕入先提示_開始日
        OR DELETED.仕入先提示_終了日 <> INSERTED.仕入先提示_終了日
        OR DELETED.コメント <> INSERTED.コメント
        OR DELETED.仕入先提示_コメント <> INSERTED.仕入先提示_コメント
		OR DELETED.ﾕｰｻﾞID <> INSERTED.ﾕｰｻﾞID
		OR DELETED.更新日付 <> INSERTED.更新日付
	
	IF @shinseiNo IS NOT Null
	BEGIN
		INSERT INTO T_WF_得意先特別条件情報_履歴
			(申請NO,枝番,履歴番号,ステータスCD,ステータス更新日時,仕入先CD,仕入先担当者CD,仕入先通知メールアドレス,企業CD,店舗CD,企業担当者,依頼日,回答希望日,得意先コード,得意先名,商品コード,商品名,入数,通常NET,条件額,最終NET,通常NET入力可否フラグ,条件額入力可否フラグ,
			最終NET入力可否フラグ,開始日,終了日,継続区分,仕入先提示_通常NET,仕入先提示_条件額,仕入先提示_最終NET,仕入先提示_開始日,仕入先提示_終了日,コメント,仕入先提示_コメント,ﾕｰｻﾞID,更新日付)
		SELECT 
		(申請NO,枝番,履歴番号 + 1,ステータスCD,ステータス更新日時,仕入先CD,仕入先担当者CD,仕入先通知メールアドレス,企業CD,店舗CD,企業担当者,依頼日,回答希望日,得意先コード,得意先名,商品コード,商品名,入数,通常NET,条件額,最終NET,通常NET入力可否フラグ,条件額入力可否フラグ,
			最終NET入力可否フラグ,開始日,終了日,継続区分,仕入先提示_通常NET,仕入先提示_条件額,仕入先提示_最終NET,仕入先提示_開始日,仕入先提示_終了日,コメント,仕入先提示_コメント,ﾕｰｻﾞID,更新日付)
		FROM DELETED
	END
GO

ALTER TABLE [dbo].[T_WF_得意先特別条件情報] ENABLE TRIGGER [TR_得意先特別条件情報_履歴]
GO


