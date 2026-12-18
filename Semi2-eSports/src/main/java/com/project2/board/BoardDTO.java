package com.project2.board;

import java.sql.Timestamp;

public class BoardDTO {

	private int boardIdx;
	private int memberIdx;
	private Integer matchIdx;
	private String category;
	private String title;
	private String content;
	private int hitCnt;
	private Timestamp regDate;
	private String writerName;
	private String matchTitle;
	private int commentCount;
	private int likeCount;
	private boolean likedByMe;

	public BoardDTO() {

	}

	public BoardDTO(int boardIdx, int memberIdx, Integer matchIdx, String category, String title, String content,
			int hitCnt, Timestamp regDate, String writerName, String matchTitle, int commentCount, int likeCount,
			boolean likedByMe) {
		super();
		this.boardIdx = boardIdx;
		this.memberIdx = memberIdx;
		this.matchIdx = matchIdx;
		this.category = category;
		this.title = title;
		this.content = content;
		this.hitCnt = hitCnt;
		this.regDate = regDate;
		this.writerName = writerName;
		this.matchTitle = matchTitle;
		this.commentCount = commentCount;
		this.likeCount = likeCount;
		this.likedByMe = likedByMe;
	}

	public int getBoardIdx() {
		return boardIdx;
	}

	public void setBoardIdx(int boardIdx) {
		this.boardIdx = boardIdx;
	}

	public int getMemberIdx() {
		return memberIdx;
	}

	public void setMemberIdx(int memberIdx) {
		this.memberIdx = memberIdx;
	}

	public Integer getMatchIdx() {
		return matchIdx;
	}

	public void setMatchIdx(Integer matchIdx) {
		this.matchIdx = matchIdx;
	}

	public String getCategory() {
		return category;
	}

	public void setCategory(String category) {
		this.category = category;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
	}

	public int getHitCnt() {
		return hitCnt;
	}

	public void setHitCnt(int hitCnt) {
		this.hitCnt = hitCnt;
	}

	public Timestamp getRegDate() {
		return regDate;
	}

	public void setRegDate(Timestamp regDate) {
		this.regDate = regDate;
	}

	public String getWriterName() {
		return writerName;
	}

	public void setWriterName(String writerName) {
		this.writerName = writerName;
	}

	public String getMatchTitle() {
		return matchTitle;
	}

	public void setMatchTitle(String matchTitle) {
		this.matchTitle = matchTitle;
	}

	public int getCommentCount() {
		return commentCount;
	}

	public void setCommentCount(int commentCount) {
		this.commentCount = commentCount;
	}

	public int getLikeCount() {
		return likeCount;
	}

	public void setLikeCount(int likeCount) {
		this.likeCount = likeCount;
	}

	public boolean isLikedByMe() {
		return likedByMe;
	}

	public void setLikedByMe(boolean likedByMe) {
		this.likedByMe = likedByMe;
	}

}