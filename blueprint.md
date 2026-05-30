# Project Blueprint

## Overview

This document outlines the architecture and features of the StudyMitra Flutter application. The app is designed to provide educational resources to students, with a focus on live tests, courses, and short educational videos. It has a student-facing side and an admin panel for managing content.

## Style and Design

- **Theme:** The app uses the Material 3 design system with a purple color scheme.
- **Fonts:** Google Fonts are used for typography to ensure a consistent and visually appealing look.
- **Layout:** The layout is designed to be clean, intuitive, and responsive, providing a good user experience on both mobile and web platforms.

## Features

### Authentication

- Students can register and log in using Firebase Authentication.
- The app supports different user roles (student and admin).

### Admin Panel

- **Dashboard:** An admin dashboard provides an overview of the app's content and user activity.
- **Content Management:** Admins can manage various types of content, including notes, question papers, and syllabus.
- **Live Tests:**
    - Admins can create and manage live tests, including setting the title, subject, and duration.
    - They can add questions to each test, with multiple-choice options and a correct answer.
    - Admins can view the results of live tests, including the scores of all students who took the test.
    - They can publish the results, which makes them visible to the students.
- **Shorts Gyan:**
    - Admins can add and manage short educational videos.
    - They can provide a title, video URL, and thumbnail URL for each short, or upload a thumbnail image.
    - Admins can delete shorts from the admin panel.

### Student Features

- **Dashboard:** A student dashboard provides access to all the available study materials.
- **Live Tests:**
    - Students can see a list of available live tests.
    - They can register for a test and receive a unique code to check their results.
    - Students can take the test during the scheduled time.
    - After the results are published by the admin, students can check their scores using their unique code.
- **Study Materials:** Students can access notes, question papers, and syllabus for various subjects.
- **Shorts Gyan:**
    - Students can watch short educational videos in a dedicated "Shorts Gyan" section.
    - The videos are displayed in a scrollable feed, similar to popular short-video platforms.
    - Students can share the videos with others.
    - The app tracks the view count for each short.
- **Search:**
    - Students can search for courses using the search bar on the home screen.

## Current Plan

- The current focus is on enhancing the app with the "Shorts Gyan" feature, allowing admins to upload and manage short videos, and students to watch and share them. The implementation includes a new screen for watching shorts, updates to the admin panel, and the necessary backend infrastructure on Firebase. The admin can now add shorts by providing a video URL and a thumbnail URL.
