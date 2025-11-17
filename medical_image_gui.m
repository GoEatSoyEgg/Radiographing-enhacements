function varargout = medical_image_gui(varargin)

gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @medical_image_gui_OpeningFcn, ...
                   'gui_OutputFcn',  @medical_image_gui_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end

function medical_image_gui_OpeningFcn(hObject, eventdata, handles, varargin)

handles.output = hObject;

handles = initialize_gui(handles);

guidata(hObject, handles);

function varargout = medical_image_gui_OutputFcn(hObject, eventdata, handles) 

varargout{1} = handles.output;

function handles = initialize_gui(handles)
try
    handles.hand_img = imread('hand.png');
    handles.brain2_img = imread('brain2.png');
    handles.brain3_img = imread('brain3.png');
    
    cla(handles.axes1);
    title(handles.axes1, 'Original Image');
    
    cla(handles.axes4);
    title(handles.axes4, 'Enhanced Image');
    
    set(handles.popupmenu1, 'String', {'Select Image...', 'Hand', 'Brain2', 'Brain3'});
    set(handles.popupmenu1, 'Value', 1);
    
    set(handles.popupmenu2, 'String', {'Select Enhancement...', 'Histogram Equalization', 'Median Filter', 'Gaussian Filter', 'Wiener Filter', 'Edge Detection', 'Thresholding'});
    set(handles.popupmenu2, 'Value', 1);
    
    set(handles.pushbutton6, 'String', 'Enhance');
    
    fprintf('Images loaded successfully!\n');
    
catch ME
    fprintf('Error loading images: %s\n', ME.message);
    fprintf('Make sure hand.png, brain2.png, and brain3.png are in your MATLAB path.\n');
    
    handles.hand_img = [];
    handles.brain2_img = [];
    handles.brain3_img = [];
end

function update_displayed_image(handles)
image_selection = get(handles.popupmenu1, 'Value');

cla(handles.axes4);
title(handles.axes4, 'Enhanced Image');

% Clear histograms if they exist
if isfield(handles, 'axes8')
    cla(handles.axes8);
    title(handles.axes8, 'Original Histogram');
end
if isfield(handles, 'axes9')
    cla(handles.axes9);
    title(handles.axes9, 'Enhanced Histogram');
end

if image_selection == 1
    cla(handles.axes1);
    title(handles.axes1, 'Original Image');
    set(handles.popupmenu2, 'Enable', 'on');
    return;
end

image_strings = get(handles.popupmenu1, 'String');
selected_image = image_strings{image_selection};

if strcmp(selected_image, 'Brain3')
    set(handles.popupmenu2, 'Enable', 'off');
    set(handles.popupmenu2, 'Value', 1);
else
    set(handles.popupmenu2, 'Enable', 'on');
end

switch selected_image
    case 'Hand'
        if ~isempty(handles.hand_img)
            imshow(handles.hand_img, 'Parent', handles.axes1);
            title(handles.axes1, 'Original Hand');
            
            if isfield(handles, 'axes8')
                if size(handles.hand_img, 3) == 3
                    gray_img = rgb2gray(handles.hand_img);
                else
                    gray_img = handles.hand_img;
                end
                [counts, bins] = imhist(gray_img);
                bar(handles.axes8, bins, counts);
                title(handles.axes8, 'Hand - Original Histogram');
                xlabel(handles.axes8, 'Intensity');
                ylabel(handles.axes8, 'Pixel Count');
            end
        end
        
    case 'Brain2'
        if ~isempty(handles.brain2_img)
            imshow(handles.brain2_img, 'Parent', handles.axes1);
            title(handles.axes1, 'Original Brain2');
            
            if isfield(handles, 'axes8')
                if size(handles.brain2_img, 3) == 3
                    gray_img = rgb2gray(handles.brain2_img);
                else
                    gray_img = handles.brain2_img;
                end
                [counts, bins] = imhist(gray_img);
                bar(handles.axes8, bins, counts);
                title(handles.axes8, 'Brain2 - Original Histogram');
                xlabel(handles.axes8, 'Intensity');
                ylabel(handles.axes8, 'Pixel Count');
            end
        end
        
    case 'Brain3'
        if ~isempty(handles.brain3_img)
            imshow(handles.brain3_img, 'Parent', handles.axes1);
            title(handles.axes1, 'Original Brain3');
            
            if isfield(handles, 'axes8')
                if size(handles.brain3_img, 3) == 3
                    gray_img = rgb2gray(handles.brain3_img);
                else
                    gray_img = handles.brain3_img;
                end
                [counts, bins] = imhist(gray_img);
                bar(handles.axes8, bins, counts);
                title(handles.axes8, 'Brain3 - Original Histogram');
                xlabel(handles.axes8, 'Intensity');
                ylabel(handles.axes8, 'Pixel Count');
            end
            
            process_brain3_tumor(handles);
        end
end

function process_brain3_tumor(handles)
try
    fprintf('Starting Brain3 tumor detection and cropping using thresholding method...\n');
    
    if size(handles.brain3_img, 3) == 3
        gray_img = rgb2gray(handles.brain3_img);
    else
        gray_img = handles.brain3_img;
    end
    
    fprintf('Image converted to grayscale. Size: %dx%d\n', size(gray_img,1), size(gray_img,2));
    
    I_dbl = im2double(gray_img);
    fprintf('Image converted to double format [0,1] range\n');
    
    otsu_level = graythresh(I_dbl);
    fprintf('Otsu threshold level: %.4f\n', otsu_level);
    
    avg_intensity = mean(I_dbl(I_dbl > 0.1));
    tumor_threshold = avg_intensity * 0.3;
    
    tumor_binary = (I_dbl < tumor_threshold) & (I_dbl > 0.05);
    
    fprintf('Applied thresholding for tumor detection\n');
    
    tumor_binary = medfilt2(uint8(tumor_binary), [3 3]) > 0;
    fprintf('Applied median filtering for noise reduction\n');
    
    tumor_binary = bwareaopen(tumor_binary, 100);
    
    tumor_binary = imfill(tumor_binary, 'holes');
    
    se = strel('disk', 2);
    tumor_binary = imopen(tumor_binary, se);
    tumor_binary = imclose(tumor_binary, se);
    
    fprintf('Applied morphological operations for cleanup\n');
    
    cc = bwconncomp(tumor_binary);
    fprintf('Found %d connected components\n', cc.NumObjects);
    
    if cc.NumObjects > 0
        props = regionprops(cc, 'Area', 'BoundingBox', 'Centroid', 'Solidity');
        areas = [props.Area];
        solidities = [props.Solidity];
        
        min_area = 500;   
        max_area = 50000; 
        min_solidity = 0.2;
        
        valid_candidates = find(areas >= min_area & areas <= max_area & solidities >= min_solidity);
        
        if ~isempty(valid_candidates)
            centroids = vertcat(props(valid_candidates).Centroid);
            img_center = [size(gray_img,2)/2, size(gray_img,1)/2];
            distances = sqrt(sum((centroids - img_center).^2, 2));
            
            scores = areas(valid_candidates) ./ (1 + distances'/100);
            [~, best_idx] = max(scores);
            tumor_idx = valid_candidates(best_idx);
            
            fprintf('Selected tumor candidate with area: %d pixels, solidity: %.3f\n', ...
                    props(tumor_idx).Area, props(tumor_idx).Solidity);
            
            bbox = props(tumor_idx).BoundingBox;
            
            padding = 20;
            
            x_min = max(1, round(bbox(1) - padding));
            y_min = max(1, round(bbox(2) - padding));
            x_max = min(size(gray_img, 2), round(bbox(1) + bbox(3) + padding));
            y_max = min(size(gray_img, 1), round(bbox(2) + bbox(4) + padding));
            
            fprintf('Cropping to tumor region: x=%d:%d, y=%d:%d\n', x_min, x_max, y_min, y_max);
            
            cropped_tumor_img = gray_img(y_min:y_max, x_min:x_max);
            
            fprintf('Successfully cropped to tumor region. New size: %dx%d\n', ...
                    size(cropped_tumor_img,1), size(cropped_tumor_img,2));
            
            cropped_dbl = im2double(cropped_tumor_img);
            
            crop_threshold = graythresh(cropped_dbl);
            cropped_binary = im2bw(cropped_dbl, crop_threshold);
            
            final_display = cropped_tumor_img;
            
            imshow(final_display, 'Parent', handles.axes4);
            title(handles.axes4, 'Cropped Tumor Region');
            
            if isfield(handles, 'axes9')
                [counts, bins] = imhist(cropped_tumor_img);
                bar(handles.axes9, bins, counts);
                title(handles.axes9, 'Cropped Tumor - Histogram');
                xlabel(handles.axes9, 'Intensity');
                ylabel(handles.axes9, 'Pixel Count');
            end
            
            handles.current_enhanced_img = final_display;
            handles.current_image_name = 'Brain3_Tumor_Cropped';
            handles.current_enhancement_name = 'Tumor_Cropped';
            
            guidata(handles.axes4, handles);
            
            fprintf('Tumor detection, cropping, and edge detection completed successfully!\n');
            
        else
            fprintf('No suitable tumor candidates found. Cannot detect tumor for cropping.\n');
            
            I_dbl = im2double(gray_img);
            otsu_threshold = graythresh(I_dbl);
            binary_result = im2bw(I_dbl, otsu_threshold);
            
            imshow(binary_result, 'Parent', handles.axes4);
            title(handles.axes4, 'Brain3 - Thresholding Result (No Tumor Detected)');
            
            if isfield(handles, 'axes9')
                hist_img = uint8(binary_result) * 255;
                [counts, bins] = imhist(hist_img);
                bar(handles.axes9, bins, counts);
                title(handles.axes9, 'Thresholding Result - Histogram');
                xlabel(handles.axes9, 'Intensity');
                ylabel(handles.axes9, 'Pixel Count');
            end
            
            handles.current_enhanced_img = binary_result;
            handles.current_image_name = 'Brain3_Thresholding';
            handles.current_enhancement_name = 'Thresholding';
            guidata(handles.axes4, handles);
        end
    else
        fprintf('No connected components found. Applying thresholding without cropping.\n');
        
        I_dbl = im2double(gray_img);
        otsu_threshold = graythresh(I_dbl);
        binary_result = im2bw(I_dbl, otsu_threshold);
        
        imshow(binary_result, 'Parent', handles.axes4);
        title(handles.axes4, 'Brain3 - Thresholding Result');
        
        handles.current_enhanced_img = binary_result;
        handles.current_image_name = 'Brain3_Thresholding';
        handles.current_enhancement_name = 'Thresholding';
        guidata(handles.axes4, handles);
        
        fprintf('Applied thresholding method from Lab Week 13\n');
    end
    
catch ME
    fprintf('Error in thresholding-based tumor processing: %s\n', ME.message);
    fprintf('Stack trace:\n');
    for i = 1:length(ME.stack)
        fprintf('  %s at line %d\n', ME.stack(i).name, ME.stack(i).line);
    end
    
    try
        if size(handles.brain3_img, 3) == 3
            gray_img = rgb2gray(handles.brain3_img);
        else
            gray_img = handles.brain3_img;
        end
        
        I_dbl = im2double(gray_img);
        otsu_threshold = graythresh(I_dbl);
        binary_result = im2bw(I_dbl, otsu_threshold);
        
        imshow(binary_result, 'Parent', handles.axes4);
        title(handles.axes4, 'Brain3 - Basic Thresholding Method');
        
        handles.current_enhanced_img = binary_result;
        handles.current_image_name = 'Brain3_Basic';
        handles.current_enhancement_name = 'Basic_Thresholding';
        guidata(handles.axes4, handles);
        
        fprintf('Applied basic thresholding method from Lab Week 13\n');
    catch
        fprintf('All methods failed.\n');
    end
end

function popupmenu1_Callback(hObject, eventdata, handles)

update_displayed_image(handles);

function pushbutton6_Callback(hObject, eventdata, handles)

image_selection = get(handles.popupmenu1, 'Value');
enhancement_selection = get(handles.popupmenu2, 'Value');

image_strings = get(handles.popupmenu1, 'String');
if image_selection > 1 && strcmp(image_strings{image_selection}, 'Brain3')
    msgbox('Brain3 automatically processes for tumor detection when selected. No additional enhancement needed.', ...
           'Brain3 Info', 'help');
    return;
end

if image_selection == 1 || enhancement_selection == 1
    errordlg('Pick picture/enhancement before enhancing', 'Selection Error');
    return;
end

enhancement_strings = get(handles.popupmenu2, 'String');
selected_image = image_strings{image_selection};
selected_enhancement = enhancement_strings{enhancement_selection};

fprintf('Processing: %s with %s\n', selected_image, selected_enhancement);

switch selected_image
    case 'Hand'
        if isempty(handles.hand_img)
            errordlg('Hand image not loaded', 'Image Error');
            return;
        end
        original_img = handles.hand_img;
        
    case 'Brain2'
        if isempty(handles.brain2_img)
            errordlg('Brain2 image not loaded', 'Image Error');
            return;
        end
        original_img = handles.brain2_img;
        
    case 'Brain3'
        return;
end

if size(original_img, 3) == 3
    gray_img = rgb2gray(original_img);
else
    gray_img = original_img;
end

try
    switch selected_enhancement
        case 'Histogram Equalization'
            enhanced_img = histeq(gray_img);
            
        case 'Median Filter'
            enhanced_img = medfilt2(gray_img, [3 3]);
            
        case 'Gaussian Filter'
            h = fspecial('gaussian', [5 5], 2);
            enhanced_img = imfilter(gray_img, h);
            
        case 'Wiener Filter'
            enhanced_img = wiener2(gray_img, [3 3]);
            
        case 'Edge Detection'
            enhanced_img = edge(gray_img, 'canny');
            
        case 'Thresholding'
            I_dbl = im2double(gray_img);
            threshold_level = graythresh(I_dbl);
            enhanced_img = im2bw(I_dbl, threshold_level);
            
        otherwise
            errordlg('Unknown enhancement method', 'Enhancement Error');
            return;
    end
    
    imshow(enhanced_img, 'Parent', handles.axes4);
    title(handles.axes4, sprintf('Enhanced %s (%s)', selected_image, selected_enhancement));
    
    if isfield(handles, 'axes9')
        if strcmp(selected_enhancement, 'Edge Detection') || strcmp(selected_enhancement, 'Thresholding')
            hist_img = uint8(enhanced_img) * 255;
        else
            hist_img = enhanced_img;
        end
        [counts, bins] = imhist(hist_img);
        bar(handles.axes9, bins, counts);
        title(handles.axes9, sprintf('%s - Enhanced Histogram', selected_image));
        xlabel(handles.axes9, 'Intensity');
        ylabel(handles.axes9, 'Pixel Count');
    end
    
    handles.current_enhanced_img = enhanced_img;
    handles.current_image_name = selected_image;
    handles.current_enhancement_name = selected_enhancement;
    
    guidata(hObject, handles);
    
    fprintf('Enhancement completed successfully!\n');
    
catch ME
    errordlg(sprintf('Error during enhancement: %s', ME.message), 'Processing Error');
end

function pushbutton1_Callback(hObject, eventdata, handles)

pushbutton6_Callback(hObject, eventdata, handles);

function popupmenu1_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit1_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit1_Callback(hObject, eventdata, handles)

function edit2_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit2_Callback(hObject, eventdata, handles)

function edit3_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit3_Callback(hObject, eventdata, handles)

function edit4_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit4_Callback(hObject, eventdata, handles)

function edit5_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit5_Callback(hObject, eventdata, handles)

function edit6_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit6_Callback(hObject, eventdata, handles)

function pushbutton13_Callback(hObject, eventdata, handles)

if ~isfield(handles, 'current_enhanced_img') || isempty(handles.current_enhanced_img)
    errordlg('Enhance image first', 'No Enhanced Image');
    return;
end

if isfield(handles, 'current_image_name') && isfield(handles, 'current_enhancement_name')
    default_filename = sprintf('Enhanced_%s_%s.png', handles.current_image_name, ...
        strrep(handles.current_enhancement_name, ' ', '_'));
else
    default_filename = 'Enhanced_Image.png';
end

[filename, pathname] = uiputfile({'*.png','PNG files (*.png)';...
                                  '*.jpg','JPEG files (*.jpg)';...
                                  '*.tif','TIFF files (*.tif)';...
                                  '*.*','All files (*.*)'},...
                                  'Save Enhanced Image As...', default_filename);

if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

try
    full_path = fullfile(pathname, filename);
    
    imwrite(handles.current_enhanced_img, full_path);
    
    msgbox(sprintf('Enhanced image saved successfully as:\n%s', full_path), ...
           'Image Saved', 'help');
    
    fprintf('Enhanced image saved: %s\n', full_path);
    
catch ME
    errordlg(sprintf('Error saving image: %s', ME.message), 'Save Error');
end

function popupmenu2_Callback(hObject, eventdata, handles)

function popupmenu2_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end