USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_得意先特別条件情報_履歴]    Script Date: 2025/06/06 17:38:22 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE  TRIGGER [dbo].[TR_得意先特別条件情報_履歴]
ON     [dbo].[T_WF_得意先特別条件情報]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■    関数名      :    TR_得意先特別条件情報_履歴
■    機能概要    :    T_WF_得意先特別条件情報変更時の履歴保持対応
■    備考        :
■    更新履歴    :  Rev 25.6.6 V2A9-415 V2A9-415 得意先特別条件設定を利用したリベート管理機能開発（s-1179） by 戸田     
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
    BEGIN
        INSERT INTO T_WF_得意先特別条件情報_履歴
            (申請NO
            ,枝番
            ,履歴番号
            ,ステータスCD
            ,ステータス更新日時
            ,仕入先CD
            ,仕入先担当者CD
            ,仕入先通知メールアドレス
            ,企業CD
            ,店舗CD
            ,企業担当者
            ,依頼日
            ,回答希望日
            ,得意先コード
            ,得意先名
            ,商品コード
            ,商品名
            ,入数
            ,通常NET
            ,条件額
            ,最終NET
            ,通常NET入力可否フラグ
            ,条件額入力可否フラグ
            ,最終NET入力可否フラグ
            ,開始日
            ,終了日
            ,継続区分
            ,仕入先提示_通常NET
            ,仕入先提示_条件額
            ,仕入先提示_最終NET
            ,仕入先提示_開始日
            ,仕入先提示_終了日
            ,コメント
            ,仕入先提示_コメント
            ,ﾕｰｻﾞID
            ,更新日付
            ,履歴登録日時)
        SELECT 
            DELETED.申請NO
            ,DELETED.枝番
            ,ISNULL(T_WF_得意先特別条件情報_履歴.Max履歴番号,0) + 1 AS 履歴番号
            ,DELETED.ステータスCD
            ,DELETED.ステータス更新日時
            ,DELETED.仕入先CD
            ,DELETED.仕入先担当者CD
            ,DELETED.仕入先通知メールアドレス
            ,DELETED.企業CD
            ,DELETED.店舗CD
            ,DELETED.企業担当者
            ,DELETED.依頼日
            ,DELETED.回答希望日
            ,DELETED.得意先コード
            ,DELETED.得意先名
            ,DELETED.商品コード
            ,DELETED.商品名
            ,DELETED.入数
            ,DELETED.通常NET
            ,DELETED.条件額
            ,DELETED.最終NET
            ,DELETED.通常NET入力可否フラグ
            ,DELETED.条件額入力可否フラグ
            ,DELETED.最終NET入力可否フラグ
            ,DELETED.開始日
            ,DELETED.終了日
            ,DELETED.継続区分
            ,DELETED.仕入先提示_通常NET
            ,DELETED.仕入先提示_条件額
            ,DELETED.仕入先提示_最終NET
            ,DELETED.仕入先提示_開始日
            ,DELETED.仕入先提示_終了日
            ,DELETED.コメント
            ,DELETED.仕入先提示_コメント
            ,DELETED.ﾕｰｻﾞID
            ,DELETED.更新日付
            ,FORMAT(getdate(), 'yyyy/MM/dd HH:mm:ss')
            FROM DELETED 
            OUTER APPLY (
        SELECT MAX(履歴番号) AS Max履歴番号
        FROM T_WF_得意先特別条件情報_履歴
        WHERE DELETED.申請NO = T_WF_得意先特別条件情報_履歴.申請NO AND DELETED.枝番 = T_WF_得意先特別条件情報_履歴.枝番
    ) AS T_WF_得意先特別条件情報_履歴
    END
GO

ALTER TABLE [dbo].[T_WF_得意先特別条件情報] ENABLE TRIGGER [TR_得意先特別条件情報_履歴]
GO


